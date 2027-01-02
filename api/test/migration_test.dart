import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:butterfly_api/butterfly_api.dart'
    hide VerticalAlignment, HorizontalAlignment;
import 'package:butterfly_api/butterfly_text.dart';
import 'package:dart_leap/dart_leap.dart';
import 'package:test/test.dart';

class _TrackedPage extends ArchiveFile {
  _TrackedPage(String name)
    : super.bytes(
        '$kPagesArchiveDirectory/$name.json',
        utf8.encode('{"layers":[]}'),
      );

  int reads = 0;

  @override
  Uint8List get content {
    reads++;
    return super.content;
  }
}

void main() {
  test('opening a v13 page does not decompress its neighbors', () {
    final other = _TrackedPage('1.Other');
    final archive = Archive()
      ..addFile(
        ArchiveFile.bytes(
          kMetaArchiveFile,
          utf8.encode('{"fileVersion":13,"type":"document"}'),
        ),
      )
      ..addFile(_TrackedPage('0.First'))
      ..addFile(other);
    final note = NoteData.fromArchive(archive);
    expect(note.getPage('First'), isNotNull);
    expect(other.reads, 0);
    expect(note.getPage('Other'), isNotNull);
    expect(other.reads, greaterThan(0));
  });

  group('Document migration', () {
    test(
      'v13 leaves current pages intact and ignores unrelated archive entries',
      () {
        final original = utf8.encode(
          '{ "layers": [], "extension": "untouched" }',
        );
        final data = NoteData(Archive())
            .setMetadata(
              const FileMetadata(type: NoteFileType.document, fileVersion: 13),
            )
            .setAsset('$kPagesArchiveDirectory/0.First.json', original)
            .setAsset(
              '$kPagesArchiveDirectory/.DS_Store',
              utf8.encode('binary'),
            );
        final migrated = NoteData.fromData(data.exportAsBytes());
        expect(migrated.getMetadata()!.fileVersion, 13);
        expect(migrated.state.isDirty, isFalse);
        expect(migrated.getPages(), ['First']);
        expect(migrated.getRawPage('First'), original);
        final inserted = migrated.setPage(const DocumentPage(), 'Before', 0).$1;
        expect(inserted.getRawPage('First'), original);
        expect(
          inserted.getAsset('$kPagesArchiveDirectory/.DS_Store'),
          utf8.encode('binary'),
        );
      },
    );

    for (final invalid in ['{', '{"layers":42,"tools":42}']) {
      test('v13 reports malformed entries at read time: $invalid', () {
        final raw = utf8.encode(invalid);
        final data = NoteData(Archive())
            .setMetadata(
              const FileMetadata(type: NoteFileType.document, fileVersion: 13),
            )
            .setAsset(kInfoArchiveFile, raw)
            .setRawPage(raw)
            .$1;
        final reopened = NoteData.fromData(data.exportAsBytes());
        expect(reopened.state.isDirty, isFalse);
        expect(reopened.getRawPage(), raw);
        expect(reopened.getAsset(kInfoArchiveFile), raw);
        expect(() => reopened.getPage(), throwsFormatException);
        expect(reopened.getInfo, throwsFormatException);
      });
    }

    test('inserting a page never decodes or rewrites unrelated pages', () {
      final raw = utf8.encode('{"layers":[{"content":[{"type":"future"}]}]}');
      final data = NoteData(Archive()).setRawPage(raw, 'Future').$1;
      final inserted = data.setPage(const DocumentPage(), 'Before', 0).$1;
      expect(inserted.getRawPage('Future'), raw);
      expect(() => inserted.getPage('Future'), throwsFormatException);
    });

    test('v7 migrates raw SVG and preserves existing image sources', () {
      const source = 'data:image/png;base64,AQID';
      final data = NoteData.fromData(
        utf8.encode(
          jsonEncode({
            'fileVersion': 7,
            'type': 'document',
            'painters': [],
            'content': [
              {'type': 'svg', 'data': '<svg/>', 'width': 10, 'height': 5},
              {'type': 'image', 'source': source, 'width': 10, 'height': 5},
            ],
          }),
        ),
      );
      final page = NoteData.fromData(data.exportAsBytes()).getPage()!;
      expect(
        UriData.parse((page.content.first as SvgElement).source)
            .contentAsString(),
        '<svg/>',
      );
      expect((page.content.last as ImageElement).source, source);
    });

    test('v13 recovers a legacy label nested by the old v6 migrator', () {
      final original = {
        'type': 'label',
        'text': 'Recover me',
        'layer': 'Old',
        'property': {'size': 24.0},
      };
      final page = {
        'layers': [
          {
            'content': [
              {
                'type': 'text',
                'property': {
                  'type': 'defined',
                  'paragraph': {'type': 'defined', 'span': original},
                },
              },
            ],
          },
        ],
      };
      final input = NoteData(Archive())
          .setMetadata(
            const FileMetadata(type: NoteFileType.document, fileVersion: 13),
          )
          .setRawPage(utf8.encode(jsonEncode(page)))
          .$1;
      final data = NoteData.fromData(input.exportAsBytes());
      expect(data.getMetadata()!.fileVersion, 13);
      expect(data.getAsset(kMetaArchiveFile), input.getAsset(kMetaArchiveFile));
      final reopened = NoteData.fromData(data.exportAsBytes());
      expect(reopened.getMetadata()!.fileVersion, 13);
      expect(reopened.state.isDirty, isFalse);
      final raw = reopened.getRawPage()!;
      expect(reopened.getRawPage(), same(raw));
      final preview = DocumentPage.fromJson(jsonDecode(utf8.decode(raw)));
      expect(
        (preview.content.single as TextElement).area.paragraph.text,
        'Recover me',
      );
      final text = reopened.getPage()!.content.single as TextElement;
      expect(text.area.paragraph.text, 'Recover me');
      expect(text.collection, 'Old');
    });

    for (final kind in ['label', 'image', 'svg']) {
      test('v6 migrates $kind with its content and placement', () async {
        final input = jsonDecode(
          await File('test/assets/document_v1.bfly').readAsString(),
        ) as Map;
        final item = {
          'type': kind,
          'layer': 'Notes',
          'position': {'x': 23.0, 'y': 42.0},
          if (kind == 'label') ...{
            'text': 'Original',
            'property': {
              'type': 'label',
              'size': 18.0,
              'horizontalAlignment': 'center',
              'verticalAlignment': 'bottom',
            },
          } else ...{
            'width': 100,
            'height': 50,
            if (kind == 'image')
              'pixels': base64Encode([1, 2, 3])
            else
              'data': '<svg/>',
          },
        };
        (input['content'] as List).add(item);
        final data = NoteData.fromData(utf8.encode(jsonEncode(input)));
        final reopened = NoteData.fromData(data.exportAsTextBytes());
        final element = reopened.getPage()!.content.last;
        expect(element.collection, 'Notes');
        expect(element.toJson()['position'], item['position']);
        switch (kind) {
          case 'label':
            final area = (element as TextElement).area;
            expect(area.paragraph.text, 'Original');
            expect(area.areaProperty.alignment, VerticalAlignment.bottom);
            final property =
                area.paragraph.property as DefinedParagraphProperty;
            expect(property.alignment, HorizontalAlignment.center);
            expect(property.span.size, 18);
          case 'image':
            expect(
              UriData.parse((element as ImageElement).source).contentAsBytes(),
              [1, 2, 3],
            );
          case 'svg':
            expect(
              UriData.parse((element as SvgElement).source).contentAsString(),
              '<svg/>',
            );
        }
      });
    }

    test(
      'text notes keep bundled pack bytes and fonts after repeated saves',
      () {
        final pack = NoteData(Archive()).setMetadata(
          const FileMetadata(
            type: NoteFileType.pack,
            fileVersion: 11,
            name: 'Core',
          ),
        );
        final note = NoteData(Archive())
            .setMetadata(
              const FileMetadata(
                type: NoteFileType.document,
                fileVersion: kFileVersion,
              ),
            )
            .setBundledPack(pack)
            .setFont('Example.ttf', utf8.encode('font'));
        final text = note.exportAsText();
        for (final key in ['packs', 'pack']) {
          final input = {...text};
          final packs = input.remove('packs');
          input[key] = packs;
          final opened = NoteData.fromData(utf8.encode(jsonEncode(input)));
          final saved = NoteData.fromData(opened.exportAsTextBytes());
          expect(
            saved.getBundledPackData('Core'),
            note.getBundledPackData('Core'),
          );
          expect(saved.getFont('Example.ttf'), note.getFont('Example.ttf'));
        }
      },
    );

    test('text pack preserves toolbars and tool presets', () {
      final tool = PenTool(name: 'Blue');
      final pack = NoteData(Archive())
          .setMetadata(
            const FileMetadata(
              type: NoteFileType.pack,
              fileVersion: kFileVersion,
            ),
          )
          .setToolPreset('Pen', tool)
          .setToolbar('Custom', Toolbar(tools: [tool]));
      final result = NoteData.fromData(pack.exportAsTextBytes());
      expect(result.getToolPreset('Pen'), tool);
      expect(result.getToolbar('Custom')!.tools.single, tool);
    });

    for (final version in [12, 13]) {
      test('v$version restores paints in presets and embedded stamps', () {
        const pen =
            '{"type":"pen","property":{"color":4278190335,"fill":4294901760}}';
        final pack = NoteData(Archive())
            .setMetadata(
              FileMetadata(type: NoteFileType.pack, fileVersion: version),
            )
            .setAsset(
              '$kToolPresetsArchiveDirectory/Blue.json',
              utf8.encode(pen),
            )
            .setAsset(
              '$kToolbarsArchiveDirectory/Custom.json',
              utf8.encode(
                '{"tools":[{"type":"stamp","component":{"name":"Dot","item":{"elements":[$pen]}}}]}',
              ),
            );
        final opened = NoteData.fromData(pack.exportAsBytes());
        final stamp = opened.getToolbar('Custom')!.tools.single as StampTool;
        final stroke = stamp.component!.item.elements.single as PenElement;
        expect(stroke.property.paint.previewColor.value, 0xff0000ff);
        expect(stroke.property.fillPaint.previewColor.value, 0xffff0000);
        expect(
          (opened.getToolPreset('Blue') as PenTool).property,
          stroke.property,
        );
      });
    }

    test(
      'a note written by Butterfly 2.3.4 survives editing and resaving',
      () async {
        final bytes = await File('test/assets/document_v11.bfly').readAsBytes();
        final data = NoteData.fromData(bytes);
        final page = data.getPage('default')!;
        final layer = page.layers.single;
        final edited = page.copyWith(
          layers: [
            layer.copyWith(content: [...layer.content, PenElement()]),
          ],
        );
        final saved = data
            .setPage(edited, 'default')
            .$1
            .setInfo(data.getInfo()!);
        final reopened = NoteData.fromData(saved.exportAsBytes());
        final elements = reopened.getPage('default')!.content;
        expect(elements, hasLength(4));
        final text = elements.first as TextElement;
        expect(text.area.paragraph.text, 'Butterfly 2.3.4');
        expect(text.styleSheet!.name, 'Material');
        expect((elements[1] as MarkdownElement).text, '**Markdown**');
        expect((elements[2] as PenElement).points, hasLength(2));
        final info = reopened.getInfo()!;
        expect((info.tools.first as LabelTool).styleSheet!.name, 'Material');
        expect(info.exportPresets.single.name, 'Print');
      },
    );

    test('v8 drops obsolete waypoint painters and keeps usable tools', () {
      final data = NoteData(Archive())
          .setMetadata(
            const FileMetadata(type: NoteFileType.document, fileVersion: 8),
          )
          .setRawPage(
            utf8.encode('{"painters":[{"type":"waypoint"},{"type":"pen"}]}'),
          )
          .$1;
      expect(NoteData.fromData(data.exportAsBytes()).getInfo()!.tools, [
        isA<PenTool>(),
      ]);
    });

    for (final version in [12, 13]) {
      test(
        'v$version repairs partially migrated pages and pack references',
        () {
          const style = '{"pack":"Core","name":"Material"}';
          const tools =
              '''
            {"tools":[
              {"type":"label","styleSheet":$style},
              {"type":"stamp","component":{"pack":"Core","name":"Star"}}
            ]}''';
          final legacyPen = jsonEncode({
            'fill': 0xff123456,
            'color': null,
            if (version == 13) ...{
              'fillPaint': {'type': 'solid', 'color': 0xff123456},
              'paint': {'type': 'solid', 'color': 0xff000000},
            },
          });
          final page =
              '''
            {"layers":[{"id":"one","content":[
              {"type":"text","styleSheet":$style,"area":{"paragraph":{
                "textSpans":[{"text":"Hello"},{"type":"math","text":"x"}]
              }}},
              {"type":"markdown","text":"**World**","styleSheet":$style},
              {"type":"pen","property":$legacyPen}
            ]}]}''';
          final pack = NoteData(Archive())
              .setAsset(
                '$kStylesArchiveDirectory/Material.json',
                utf8.encode('{"fontFamily":"Example"}'),
              )
              .setAsset(
                '$kComponentsArchiveDirectory/Star.json',
                utf8.encode('{"elements":[{"type":"pen"}]}'),
              );
          const other = '''
            {"layers":[{"id":"two","content":[
              {"type":"markdown","text":"Current",
               "styleSheet":{"name":"Local","item":{"fontFamily":"Local font"}}},
              {"type":"pen"}
            ]}]}''';
          final data = NoteData(Archive())
              .setMetadata(
                FileMetadata(type: NoteFileType.document, fileVersion: version),
              )
              .setBundledPack(pack, 'Core')
              .setAsset(kInfoArchiveFile, utf8.encode(tools))
              .setAsset(
                '$kPagesArchiveDirectory/0.Legacy.json',
                utf8.encode(page),
              )
              .setAsset(
                '$kPagesArchiveDirectory/1.Other.json',
                utf8.encode(other),
              );
          final opened = NoteData.fromData(data.exportAsBytes());
          final saved = opened
              .setPage(opened.getPage('Legacy')!, 'Legacy')
              .$1
              .setInfo(opened.getInfo()!);
          final reopened = NoteData.fromData(saved.exportAsBytes());
          final result = reopened.getPage('Legacy')!;
          final text = result.content.first as TextElement;
          expect(text.area.paragraph.textSpans.first.text, 'Hello');
          expect(text.area.paragraph.textSpans.last, isA<MathTextSpan>());
          final current = reopened.getPage('Other')!.content;
          expect(
            (current.first as MarkdownElement).styleSheet!.item.fontFamily,
            'Local font',
          );
          expect(
            (current.last as PenElement).property.paint,
            const ElementPaint.solid(),
          );
          expect(text.styleSheet!.item.fontFamily, 'Example');
          final markdown = result.content[1] as MarkdownElement;
          expect(markdown.text, '**World**');
          expect(markdown.styleSheet!.name, 'Material');
          final pen = (result.content.last as PenElement).property;
          expect(pen.paint, ElementPaint.solid(color: SRGBColor.transparent));
          expect(
            pen.fillPaint,
            ElementPaint.solid(color: SRGBColor(0xff123456)),
          );
          final restored = reopened.getInfo()!;
          expect(restored.tools, hasLength(2));
          expect(
            (restored.tools.first as LabelTool).styleSheet!.item.fontFamily,
            'Example',
          );
          expect(
            (restored.tools.last as StampTool).component!.item.elements.single,
            isA<PenElement>(),
          );
        },
      );
    }

    test('absent pages and info can fall back to defaults', () {
      final data = NoteData(Archive());
      expect(data.getPage(), isNull);
      expect(data.getInfo(), isNull);
    });

    for (final version in [kFileVersion - 1, kFileVersion]) {
      test('opening a version $version note preserves its last edit date', () {
        final updatedAt = DateTime.utc(2020, 7, 12);
        final data = NoteData(Archive()).setMetadata(
          FileMetadata(
            type: NoteFileType.document,
            fileVersion: version,
            updatedAt: updatedAt,
          ),
        );
        final opened = NoteData.fromData(data.exportAsBytes()).getMetadata()!;
        expect(opened.fileVersion, kFileVersion);
        expect(opened.updatedAt?.toUtc(), updatedAt);
      });
    }

    test(
      'v6 preserves palettes, stroke pressure, shape style and tool order',
      () async {
        final bytes = await File('test/assets/document_v1.bfly').readAsBytes();
        final original = jsonDecode(utf8.decode(bytes)) as Map;
        final migrated = NoteData.fromData(bytes);
        final data = NoteData.fromData(migrated.exportAsTextBytes());
        for (final item in original['palettes'] as List) {
          expect(
            data.getPalette(item['name'])!.colors.map((c) => c.value),
            item['colors'],
          );
        }
        final page = data.getPage(data.getPages().single)!;
        expect(page.content, hasLength(2));
        final stroke = page.content[0] as PenElement;
        expect(stroke.points.first, const PathPoint(683, 193, 0));
        expect(stroke.points.last, const PathPoint(1131, 322, 0.5));
        expect(stroke.property.strokeWidth, 5);
        final shape = page.content[1] as ShapeElement;
        expect(shape.property.strokeWidth, 5);
        expect(shape.property.shape, isA<RectangleShape>());

        final tools = data.getInfo()!.tools;
        expect(tools, [
          isA<SelectTool>(),
          isA<PenTool>(),
          isA<EraserTool>(),
          isA<UndoTool>(),
          isA<RedoTool>(),
          isA<AreaTool>(),
          isA<CollectionTool>(),
          isA<ShapeTool>(),
          isA<StampTool>(),
          isA<LaserTool>(),
        ]);
        expect((tools[2] as EraserTool).mode, EraserMode.path);
      },
    );
  });
}
