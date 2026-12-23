import 'dart:io';
import 'dart:math';
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_text.dart';
import 'package:dart_leap/dart_leap.dart';
import 'package:test/test.dart';

DocumentPage _pageWithLayer(String layerId) =>
    DocumentPage(layers: [DocumentLayer(id: layerId)]);

void main() {
  test('saved elements expose a safe shear without changing their data', () {
    final legacyAngles = [
      -450.0,
      -270.0,
      -90.0,
      -89.999,
      89.999,
      90.0,
      270.0,
      450.0,
    ];
    final legacyElements = [
      for (final angle in legacyAngles)
        ShapeElement(
          id: 'legacy-$angle',
          firstPosition: const Point(10, 20),
          secondPosition: const Point(100, 200),
          rotation: 45,
          shear: tan(angle * pi / 180),
        ),
    ];
    final validElement = ShapeElement(
      id: 'valid-shear',
      shear: tan(45.25 * pi / 180),
    );
    final (note, pageName) = NoteData(Archive()).setPage(
      DocumentPage(
        layers: [
          DocumentLayer(content: [...legacyElements, validElement]),
        ],
      ),
      'Sheared elements',
    );
    final reopened = NoteData(ZipDecoder().decodeBytes(note.exportAsBytes()));
    final elements = reopened.getPage(pageName)!.content;
    expect(elements, [...legacyElements, validElement]);
    expect(elements.map((element) => element.safeShear), [
      for (final legacy in legacyElements)
        legacy.shear.sign * tan(89 * pi / 180),
      validElement.shear,
    ]);
  });

  test('document search includes Markdown from the unsaved current page', () {
    final (note, pageName) = NoteData(Archive())
        .setPage(const DocumentPage(), 'Notes');
    final (data, _) = note.addPage(const DocumentPage(), pageName);
    final markdown = MarkdownElement(
      text: '# Meeting notes',
      position: const Point(12, 34),
    );
    final currentPage = DocumentPage(
      layers: [
        DocumentLayer(id: 'notes', content: [markdown]),
      ],
    );

    expect(
      data.search(
        RegExp('meeting', caseSensitive: false),
        pageName,
        currentPage,
      ),
      [ElementResult(markdown.text, pageName, markdown.position, markdown)],
    );
  });

  test('page navigation keeps camera destinations local', () {
    const event = PageChanged('Notes', position: Point(10, 20), zoom: 1.75);

    expect(event.toJson(), {'type': 'pageChanged', 'pageName': 'Notes'});
    expect(
      DocumentEvent.fromJson({
        ...event.toJson(),
        'position': {'x': 30, 'y': 40},
        'zoom': 2,
      }),
      const PageChanged('Notes'),
    );
  });

  group('Pack fonts', () {
    test('font assets can be listed, inherited, and removed', () {
      final bytes = Uint8List.fromList([1, 2, 3]);
      final parent = NoteData(Archive()).setFont('Example.ttf', bytes);
      var pack = NoteData(Archive(), parent: parent);

      expect(pack.getFonts(), contains('Example.ttf'));
      expect(pack.getFont('Example.ttf'), bytes);

      pack = pack.setFont('Local.otf', bytes);
      expect(pack.getFonts(), containsAll(['Example.ttf', 'Local.otf']));
      pack = pack.removeFont('Local.otf');
      expect(pack.getFonts(), isNot(contains('Local.otf')));
    });
  });

  group('Text style fonts', () {
    test('old styles default to Roboto without fallbacks', () {
      final style = TextStyleSheet.fromJson(const {});

      expect(style.fontFamily, 'Roboto');
      expect(style.fontFamilyFallback, isEmpty);
    });
  });

  group('Highlighter options', () {
    test('new options remain disabled for old JSON', () {
      final tool = Tool.fromJson({'type': 'pen'}) as PenTool;
      final element = PadElement.fromJson({'type': 'pen'}) as PenElement;

      expect(tool.combinePaths, isFalse);
      expect(element.combineId, isNull);
    });
  });

  group('Select tool aspect ratio preference', () {
    test('older Select tool JSON defaults Keep aspect ratio to off', () {
      final tool = Tool.fromJson({'type': 'select'}) as SelectTool;

      expect(tool.keepAspectRatio, isFalse);
      expect(tool.scaleStrokeWidths, isFalse);

      final legacyTool = Tool.fromJson({
        'type': 'select',
        'proportionalResizing': true,
      }) as SelectTool;
      expect(legacyTool.scaleStrokeWidths, isTrue);
    });

    test('Aspect ratio and stroke-width scaling are saved independently', () {
      final tool = SelectTool(keepAspectRatio: true, scaleStrokeWidths: true);
      final restored = Tool.fromJson(tool.toJson()) as SelectTool;

      expect(restored.keepAspectRatio, isTrue);
      expect(restored.scaleStrokeWidths, isTrue);
      expect(restored.toJson()['proportionalResizing'], isTrue);
    });
  });

  group('AssetFileType helpers', () {
    test('fromFileExtension recognizes WebP images', () {
      expect(
        AssetFileTypeHelper.fromFileExtension('.WEBP'),
        AssetFileType.image,
      );
      expect(AssetFileTypeHelper.fromMime('image/webp'), AssetFileType.image);
    });

    test('fromFileExtension handles uppercase and dotted PDF extensions', () {
      expect(AssetFileTypeHelper.fromFileExtension('PDF'), AssetFileType.pdf);
      expect(AssetFileTypeHelper.fromFileExtension('.PDF'), AssetFileType.pdf);
    });

    test('fromFileExtension recognizes OneNote files', () {
      expect(
        AssetFileTypeHelper.fromFileExtension('.ONE'),
        AssetFileType.oneNote,
      );
      expect(
        AssetFileTypeHelper.fromFileExtension('onepkg'),
        AssetFileType.oneNotePackage,
      );
    });
  });

  test('legacy compressed PDFs are stored byte for byte when saved', () {
    final bytes = Uint8List.fromList(List.filled(2048, 42));
    const path = '$kPdfArchiveDirectory/study.pdf';
    final legacyZip = ZipEncoder().encodeBytes(
      Archive()..addFile(ArchiveFile.bytes(path, bytes)),
    );
    final legacyArchive = ZipDecoder().decodeBytes(legacyZip);
    expect(legacyArchive.findFile(path)?.compression, CompressionType.deflate);

    final saved = NoteData(legacyArchive).exportAsBytes();
    final pdf = ZipDecoder().decodeBytes(saved).findFile(path)!;
    expect(pdf.compression, CompressionType.none);
    expect(pdf.content, bytes);
  });

  test('binary note streams yield large PDF assets in chunks', () async {
    final pdf = Uint8List(2 * 1024 * 1024)..[42] = 42;
    final (note, path) = NoteData(Archive()).importPdf(pdf);
    final archive = BytesBuilder(copy: false);
    final chunkSizes = <int>[];
    await for (final chunk in note.exportAsStream()) {
      chunkSizes.add(chunk.length);
      archive.add(chunk);
    }
    expect(chunkSizes, hasLength(3));
    expect(chunkSizes.every((size) => size < pdf.length), isTrue);
    final restored = ZipDecoder().decodeBytes(
      archive.takeBytes(),
      verify: true,
    );
    expect(restored.findFile(path)?.content, pdf);
  });

  test('saving a decoded archive retains its supplied password', () {
    final (note, path) = NoteData(Archive())
        .importPdf(Uint8List.fromList([1, 2, 3]));
    final bytes = note.changePassword('test').exportAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes, password: 'test');
    final saved = NoteData.fromArchive(
      archive,
      password: 'test',
    ).exportAsBytes();
    expect(NoteFile(saved).isEncrypted(), isTrue);
    expect(NoteData.fromData(saved, password: 'test').getAsset(path), [
      1,
      2,
      3,
    ]);
  });

  test('binary note streams preserve password protection', () async {
    final pdf = Uint8List.fromList([1, 2, 3]);
    final (note, path) = NoteData(Archive()).importPdf(pdf);
    final archive = BytesBuilder(copy: false);
    await for (final chunk in note.changePassword('test').exportAsStream()) {
      archive.add(chunk);
    }
    final bytes = archive.takeBytes();
    expect(NoteFile(bytes).isEncrypted(), isTrue);
    final restored = ZipDecoder().decodeBytes(
      bytes,
      password: 'test',
      verify: true,
    );
    expect(restored.findFile(path)?.content, pdf);
  });

  group('NoteData page operations', () {
    test('getFirstPage returns a named first page from a custom template', () {
      final page = DocumentPage(
        backgrounds: [
          Background.image(source: 'background.png', width: 1, height: 1),
        ],
      );
      final (data, _) = NoteData(Archive()).setPage(page, 'Page 1');
      final template = data.createTemplate(name: 'Custom');

      expect(template.getPage(), isNull);
      final firstPage = template.getFirstPage();
      expect(firstPage, isNotNull);
      expect(firstPage!.backgrounds, hasLength(1));
      expect(
        (firstPage.backgrounds.single as ImageBackground).source,
        'background.png',
      );
    });

    test('unranked folders keep their existing paths until reordered', () {
      var data = NoteData(Archive()).setMetadata(
        const FileMetadata(type: NoteFileType.document, fileVersion: 13),
      );
      for (final id in ['4.B/Sub/Note', '7.A/Note', 'Plain/9.Note']) {
        data = data.setAsset(
          '$kPagesArchiveDirectory/$id.json',
          utf8.encode(jsonEncode(_pageWithLayer(id).toJson())),
        );
      }
      final reopened = NoteData.fromData(data.exportAsBytes());
      expect(reopened.getPages(true), [
        '4.B/Sub/Note',
        '7.A/Note',
        'Plain/9.Note',
      ]);
      expect(reopened.getPages(), ['B/Sub/Note', 'A/Note', 'Plain/Note']);
      expect(NoteData.getFolderIndex('4.B/Sub/Note', 0), -1);
      expect(NoteData.getFolderIndex('Plain/9.Note', 0), -1);
      final moved = reopened.reorderPageFolders('', [
        'B',
        'Plain',
        'A',
      ], (_, _) {});
      expect(moved.getPages(true), [
        '0.B/Sub/4.Note',
        '2.A/7.Note',
        '1.Plain/9.Note',
      ]);
      expect(moved.getPage('B/Sub/Note')!.layers.first.id, '4.B/Sub/Note');
    });

    test(
      'nested folder prefixes survive page insertion, reordering and rename',
      () {
        var data = NoteData(Archive());
        for (final name in ['Root/A/One', 'Root/B/Two', 'Root/A/3.Three']) {
          (data, _) = data.addPage(_pageWithLayer(name), name);
        }
        data = data.reorderPageFolders('Root', ['B', 'A'], (_, _) {});
        (data, _) = data.addPage(_pageWithLayer('New'), 'Root/B/New', index: 1);
        expect(data.getPages(true), [
          '0.Root/1.A/0.One',
          '0.Root/0.B/1.New',
          '0.Root/0.B/2.Two',
          '0.Root/1.A/3.3.Three',
        ]);
        data = data.reorderPage('Root/B/New', 0);
        (data, _) = data.renamePage('Root/A/One', 'Root/B/One');
        expect(data.getPages(true).first, '0.Root/0.B/0.New');
        expect(data.getPages(true)[1], '0.Root/0.B/1.One');
        expect(data.getPages().last, 'Root/A/3.Three');
      },
    );

    test('folder reordering cannot overwrite ambiguous legacy names', () {
      var data = NoteData(Archive());
      for (final id in ['0.A/2.X', '2.A/X']) {
        data = data.setAsset(
          '$kPagesArchiveDirectory/$id.json',
          utf8.encode(jsonEncode(_pageWithLayer(id).toJson())),
        );
      }
      final moved = data.reorderPageFolders('', [
        'A',
      ], (_, _) => fail('Unexpected rename'));
      expect(moved, same(data));
    });

    test('appending after deletions uses the next free index at the end', () {
      var data = NoteData(Archive());
      for (final name in ['A', 'B', 'C', 'D', 'E']) {
        (data, _) = data.addPage(_pageWithLayer(name), name);
      }
      data = data.removePage('0.A').removePage('1.B');
      (data, _) = data.addPage(_pageWithLayer('F'), 'F');
      expect(data.getPages(true), ['2.C', '3.D', '4.E', '5.F']);

      data = data.reorderPage('2.C');
      expect(data.getPages(true), ['3.D', '4.E', '5.F', '6.C']);
    });

    test('addPage keeps existing page when name collides', () {
      final (note, first) = NoteData(Archive())
          .addPage(_pageWithLayer('A'), 'Page');
      final (data, second) = note.addPage(
        _pageWithLayer('B'),
        'Page',
        addNumber: false,
      );

      expect(data.getPages(), ['Page', 'Page 2']);
      expect(data.getPage(first)?.layers.first.id, 'A');
      expect(data.getPage(second)?.layers.first.id, 'B');
    });

    test('renamePage only adds a suffix for a duplicate display name', () {
      var data = NoteData(Archive());
      (data, _) = data.setPage(_pageWithLayer('A'), 'A');
      (data, _) = data.setPage(_pageWithLayer('B'), 'B');

      final (duplicate, second) = data.renamePage('1.B', 'A');
      expect(duplicate.getPages(), ['A', 'A 2']);

      final (renamed, id) = duplicate.renamePage(second, '0.A');
      final reopened = NoteData.fromData(renamed.exportAsBytes());
      expect(reopened.getPagesWithNames(), [('A', '0.A'), ('0.A', id)]);
      expect(reopened.getPage('0.A')?.layers.first.id, 'A');
      expect(reopened.getPage(id)?.layers.first.id, 'B');
    });

    test('renaming to a later page ID leaves gaps and content intact', () {
      var data = NoteData(Archive());
      for (final name in ['A', 'B', 'C']) {
        (data, _) = data.setPage(_pageWithLayer(name), name);
      }
      final (renamed, _) = data.removePage('1.B').renamePage('0.A', '2.C');

      expect(renamed.getPages(true), ['0.2.C', '2.C']);
      expect(renamed.getPage('0.2.C')?.layers.first.id, 'A');
      expect(renamed.getPage('2.C')?.layers.first.id, 'C');
    });

    test('setPage updates existing page when using display name', () {
      var data = NoteData(Archive());
      final firstPage = _pageWithLayer('first-layer');
      final secondPage = _pageWithLayer('updated-layer');

      final (withFirstPage, firstPageName) = data.setPage(firstPage, 'Main');
      data = withFirstPage;
      final (updatedData, updatedPageName) = data.setPage(secondPage, 'Main');
      data = updatedData;

      expect(firstPageName, updatedPageName);
      expect(data.getPages().length, 1);
      expect(data.getPage('Main')?.layers.first.id, 'updated-layer');
    });

    test('reorderPage preserves names that match other page IDs', () {
      final (note, first) = NoteData(Archive())
          .addPage(_pageWithLayer('A'), '1.B');
      final (data, second) = note.addPage(_pageWithLayer('B'), 'B');

      final moved = data.reorderPage(first, data.getPages().length);

      expect(moved.getPagesWithNames(), [('B', second), ('1.B', '2.1.B')]);
      expect(moved.getPage('2.1.B')?.layers.first.id, 'A');
      expect(moved.getPage(second)?.layers.first.id, 'B');
    });

    test('renamePage returns unchanged data if source page is missing', () {
      var data = NoteData(Archive());
      final firstPage = _pageWithLayer('first-layer');
      (data, _) = data.setPage(firstPage, 'Only');

      final (renamedData, renamedName) = data.renamePage('missing', 'New Name');

      expect(identical(renamedData, data), isTrue);
      expect(renamedName, 'missing');
      expect(data.getPages(), ['Only']);
    });

    test('addPage with empty name increments numeric names', () {
      var data = NoteData(Archive());

      final (firstData, firstName) = data.addPage(_pageWithLayer('one'), '');
      data = firstData;
      final (secondData, secondName) = data.addPage(_pageWithLayer('two'), '');
      data = secondData;

      expect(firstName, isNot(equals(secondName)));
      expect(data.getPages(), ['1', '2']);
    });

    test('addPage does not append 1 when provided name is unique', () {
      var data = NoteData(Archive());

      // Start with a single untitled page (display name is '').
      (data, _) = data.setPage(_pageWithLayer('untitled-layer'), '');

      final (updatedData, newPageName) = data.addPage(
        _pageWithLayer('second-layer'),
        'Page 2',
      );
      data = updatedData;

      expect(newPageName, endsWith('.Page 2'));
      expect(data.getPages(), contains('Page 2'));
      expect(data.getPages(), isNot(contains('Page 2 1')));
      expect(data.getPage('Page 2')?.layers.first.id, 'second-layer');
    });
  });

  group('NoteData metadata conversion', () {
    test('loading preserves a newer file version', () {
      final fileVersion = kFileVersion + 1;
      final original = NoteData(Archive()).setMetadata(
        FileMetadata(
          type: NoteFileType.document,
          name: 'Future document',
          fileVersion: fileVersion,
        ),
      );

      final loaded = NoteData.fromData(original.exportAsBytes());

      expect(loaded.getMetadata()?.fileVersion, fileVersion);
    });

    test('NoteFile display reads text thumbnails and metadata', () async {
      final bytes = await File('test/assets/study.tbfly').readAsBytes();

      final display = NoteFile(bytes).display();

      expect(display, isNotNull);
      expect(display!.getMetadata()?.name, 'Study');
      expect(display.getThumbnail(), isNotNull);
      expect(display.getThumbnail(), isNotEmpty);
    });

    test('createTemplate sets template metadata and thumbnail', () {
      var data = NoteData(Archive());
      data = data.setMetadata(
        FileMetadata(
          type: NoteFileType.document,
          name: 'Original',
          description: 'Before',
          directory: 'docs',
          createdAt: DateTime.utc(2025, 1, 1),
          updatedAt: DateTime.utc(2025, 1, 1),
          fileVersion: kFileVersion,
        ),
      );
      final thumbnail = Uint8List.fromList([9, 8, 7]);

      final template = data.createTemplate(
        name: 'Template Name',
        description: 'Template Description',
        directory: 'templates',
        fileName: 'Note {date:dd.MM.yyyy} {time:HH-mm}',
        thumbnail: thumbnail,
      );

      final metadata = template.getMetadata();
      expect(metadata, isNotNull);
      expect(metadata!.type, NoteFileType.template);
      expect(metadata.name, 'Template Name');
      expect(metadata.description, 'Template Description');
      expect(metadata.directory, 'templates');
      expect(metadata.fileName, 'Note {date:dd.MM.yyyy} {time:HH-mm}');
      expect(template.getThumbnail(), equals(thumbnail));
    });

    test('createDocument with disablePages removes all pages', () {
      var data = NoteData(Archive());
      (data, _) = data.setPage(_pageWithLayer('one'), 'Page 1');
      (data, _) = data.setPage(_pageWithLayer('two'), 'Page 2');

      final createdAt = DateTime.utc(2026, 4, 8);
      final document = data.createDocument(
        name: 'Doc Name',
        createdAt: createdAt,
        disablePages: true,
      );

      final metadata = document.getMetadata();
      expect(metadata, isNotNull);
      expect(metadata!.type, NoteFileType.document);
      expect(metadata.name, 'Doc Name');
      expect(metadata.createdAt!.isAtSameMomentAs(createdAt), isTrue);
      expect(document.getPages(), isEmpty);
    });
  });

  group('NoteData assets', () {
    test('getValidAssets returns usable full paths for text export', () {
      var data = NoteData(Archive());
      final bytes = Uint8List.fromList([1, 2, 3, 4]);
      (data, _) = data.importImage(bytes, 'png');

      final assets = data.getValidAssets().toList();
      expect(assets.length, 1);
      expect(assets.first, startsWith('$kImagesArchiveDirectory/'));

      final textData = data.exportAsText();
      final exportedAssets = textData['assets'] as Map<String, dynamic>?;
      expect(exportedAssets, isNotNull);
      expect(exportedAssets!.length, 1);
      expect(
        exportedAssets.keys.first,
        startsWith('$kImagesArchiveDirectory/'),
      );
    });

    test('getAllAssets contains imported image and pdf entries', () {
      var data = NoteData(Archive());
      final imageBytes = Uint8List.fromList([1, 2, 3]);
      final pdfBytes = Uint8List.fromList([4, 5, 6]);
      final (withImage, imagePath) = data.importImage(imageBytes, 'png');
      data = withImage;
      final (withPdf, pdfPath) = data.importPdf(pdfBytes);
      data = withPdf;

      final assets = data.getAllAssets();
      expect(assets.keys, contains(imagePath));
      expect(assets.keys, contains(pdfPath));
      expect(assets[imagePath], equals(imageBytes));
      expect(assets[pdfPath], equals(pdfBytes));
    });

    test('getAllAssets contains imported texture entries', () {
      var data = NoteData(Archive());
      final textureBytes = Uint8List.fromList([8, 9, 10]);
      final (withTexture, texturePath) = data.importTexture(
        textureBytes,
        'png',
      );
      data = withTexture;

      final assets = data.getAllAssets();
      expect(texturePath, startsWith('$kTexturesArchiveDirectory/'));
      expect(assets.keys, contains(texturePath));
      expect(assets[texturePath], equals(textureBytes));
      expect(data.containsTexture(textureBytes, 'png'), isTrue);
    });

    test('importImage reuses existing asset path for identical content', () {
      var data = NoteData(Archive());
      final bytes = Uint8List.fromList([7, 7, 7, 7]);

      final (firstData, firstPath) = data.importImage(bytes, 'png');
      data = firstData;
      final (secondData, secondPath) = data.importImage(bytes, 'png');
      data = secondData;

      expect(firstPath, secondPath);
      expect(data.getAllAssets().length, 1);
      expect(data.containsImage(bytes, 'png'), isTrue);
    });
  });

  group('NoteData parent packs', () {
    test('pack assets fall back to parent pack', () {
      var parent = NoteData(Archive())
          .setPalette('parent', const ColorPalette(colors: [SRGBColor.black]))
          .setPalette('shared', const ColorPalette(colors: [SRGBColor.red]));
      final child = NoteData(
        Archive(),
        parent: parent,
      ).setPalette('child', const ColorPalette(colors: [SRGBColor.white]));

      expect(child.getPalettes(), containsAll(['parent', 'shared', 'child']));
      expect(child.getPalette('parent')?.colors, [SRGBColor.black]);
      expect(child.getPalette('child')?.colors, [SRGBColor.white]);
    });

    test('tool preset override only applies when the type matches parent', () {
      var parent = NoteData(Archive())
          .setToolPreset('matching', Tool.pen(name: 'parent pen'))
          .setToolPreset('different', Tool.eraser(name: 'parent eraser'));
      var child = NoteData(Archive(), parent: parent)
          .setToolPreset('matching', Tool.pen(name: 'child pen'))
          .setToolPreset('different', Tool.pen(name: 'child pen'));

      expect(child.getToolPreset('matching'), isA<PenTool>());
      expect(child.getToolPreset('matching')?.name, 'child pen');
      expect(child.getToolPreset('different'), isA<EraserTool>());
      expect(child.getToolPreset('different')?.name, 'parent eraser');
    });
  });

  group('ElementPaint migration', () {
    test('file version 12 colors migrate to explicit paint fields', () {
      var data = NoteData(Archive());
      data = data.setMetadata(
        FileMetadata(
          type: NoteFileType.document,
          fileVersion: 12,
          name: 'Legacy paint',
        ),
      );
      data = data.setAsset(
        '$kPagesArchiveDirectory/0.Legacy.json',
        utf8.encode(
          jsonEncode({
            'layers': [
              {
                'id': 'layer',
                'content': [
                  {
                    'type': 'pen',
                    'property': {
                      'type': 'pen',
                      'color': 0xFFFF0000,
                      'fill': 0x8000FF00,
                    },
                  },
                  {
                    'type': 'shape',
                    'property': {
                      'type': 'shape',
                      'color': 0xFF111111,
                      'shape': {'type': 'circle', 'fillColor': 0xFF0000FF},
                    },
                  },
                ],
              },
            ],
          }),
        ),
      );

      final migrated = NoteData.fromArchive(data.export());
      final page = migrated.getPage('Legacy')!;
      final pen = page.content[0] as PenElement;
      final shape = page.content[1] as ShapeElement;

      expect(
        pen.property.paint,
        ElementPaint.solid(color: SRGBColor(0xFFFF0000)),
      );
      expect(
        pen.property.fillPaint,
        ElementPaint.solid(color: SRGBColor(0x8000FF00)),
      );
      expect(
        shape.property.paint,
        ElementPaint.solid(color: SRGBColor(0xFF111111)),
      );
      expect(
        (shape.property.shape as CircleShape).fillPaint,
        ElementPaint.solid(color: SRGBColor(0xFF0000FF)),
      );
    });
  });
}
