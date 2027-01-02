import 'dart:convert';

import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_text.dart'
    show DefinedParagraphProperty;
import 'package:dart_leap/dart_leap.dart';
import 'package:test/test.dart';

NoteData _roundTrip(Map<String, dynamic> json) {
  final migrated = NoteData.fromData(utf8.encode(jsonEncode(json)));
  final saved = NoteData.fromData(migrated.exportAsBytes());
  return NoteData.fromData(saved.exportAsTextBytes());
}

const _color = 0xff012345;
const _label = {
  'type': 'label',
  'text': 'Legacy',
  'position': {'x': 12.0, 'y': 10.0},
};

void main() {
  // Document and element serializers at 97c25e898 (v1), 739da920a (v2),
  // 3f5dc8bbb (v3), v1.2.0 (v4), and v1.4.4 (v5).
  for (var version = 1; version <= 5; version++) {
    test('v$version restores document, colors, tools, and background', () {
      const pen = {'strokeWidth': 7.0, 'color': _color};
      final label = {
        'size': 24.0,
        'color': _color,
        if (version >= 2) 'decorationStyle': version < 5 ? 2 : 'dotted',
      };
      final note = _roundTrip({
        'fileVersion': version == 2 || version == 3 ? '$version' : version,
        'name': 'Notebook',
        if (version >= 4) ...{
          'createdAt': '2021-12-01T10:00:00Z',
          'handProperty': {},
        },
        if (version >= 2)
          'palettes': version < 4
              ? {
                  'Ink': [_color],
                }
              : [
                  {
                    'name': 'Ink',
                    'colors': [_color],
                  },
                ],
        'background': {
          if (version == 5) 'type': 'box',
          if (version == 1 || version == 5) 'boxWidth': 32.0 else 'width': 32.0,
        },
        'painters': [
          {
            'type': 'pen',
            if (version == 1) ...{
              'stroke-width': 7.0,
              'color': _color,
            } else if (version < 5)
              ...pen
            else
              'property': pen,
          },
          {'type': version < 5 ? 'path-eraser' : 'pathEraser'},
        ],
        'content': [
          {
            'type': version < 5 ? 'paint' : 'pen',
            'points': [
              {'x': 12.0, 'y': 8.0},
            ],
            if (version < 5) ...pen else 'property': pen,
          },
          {..._label, if (version < 5) ...label else 'property': label},
        ],
      });
      expect(note.type, NoteFileType.document);
      expect(note.name, 'Notebook');
      expect(note.getMetadata()!.fileVersion, kFileVersion);
      final page = note.getPage()!;
      final stroke = page.content.first as PenElement;
      expect(stroke.property.strokeWidth, 7);
      expect(stroke.property.paint.previewColor, const SRGBColor(_color));
      expect(stroke.points.single.x, 12);
      final paragraph = (page.content.last as TextElement).area.paragraph;
      expect(paragraph.text, 'Legacy');
      final span = (paragraph.property as DefinedParagraphProperty).span;
      expect(span.size, 24);
      expect(span.color, const SRGBColor(_color));
      if (version > 1) expect(span.decorationStyle?.name, 'dotted');
      final background = page.backgrounds.single as TextureBackground;
      expect((background.texture as PatternTexture).boxWidth, 32);
      final tools = note.getInfo()!.tools;
      expect(tools.whereType<PenTool>().single.property.strokeWidth, 7);
      expect(tools.whereType<EraserTool>().single.mode, EraserMode.path);
      if (version >= 2) {
        expect(note.getPalette('Ink')!.colors, [const SRGBColor(_color)]);
      }
    });
  }

  test('Butterfly 1.3–1.4 direct document JSON has no fileVersion or type', () {
    final note = _roundTrip({
      'name': 'Saved with AppDocument.toJson',
      'createdAt': '2022-01-02T03:04:05Z',
      'handProperty': {},
      'content': [_label],
      'painters': [],
    });
    expect(note.type, NoteFileType.document);
    expect(
      (note.getPage()!.content.single as TextElement).area.paragraph.text,
      'Legacy',
    );
    expect(
      note.getMetadata()!.createdAt!.toUtc(),
      DateTime.utc(2022, 1, 2, 3, 4, 5),
    );
  });

  for (final version in [4, 5]) {
    test('v$version retains the original image scale', () {
      final result = _roundTrip({
        'fileVersion': version,
        'content': [
          {
            'type': 'image',
            'width': 32,
            'height': 64,
            'pixels': 'AQID',
            if (version == 4)
              'scale': 1.5
            else
              'constraints': {'type': 'scaled', 'scale': 1.5},
          },
        ],
      });
      final image = result.getPage()!.content.single as ImageElement;
      expect(
        image.constraints,
        const ScaledElementConstraints(scaleX: 1.5, scaleY: 1.5),
      );
    });
  }

  test('duplicate v6 palette names keep both sets of colors', () {
    final note = _roundTrip({
      'type': 'document',
      'fileVersion': 6,
      'content': [],
      'palettes': [
        {
          'name': 'Ink',
          'colors': [0xff112233],
        },
        {
          'name': 'Ink',
          'colors': [0xff445566],
        },
      ],
    });
    expect(note.getPalette('Ink')!.colors.single.value, 0xff112233);
    expect(note.getPalette('Ink (2)')!.colors.single.value, 0xff445566);
  });

  // v1.2.0, v1.3.0, v1.4.4, v1.6.1 and v2.0.0-alpha.0 template writers.
  for (final version in [4, 5, 6, 7]) {
    test('v$version keeps template identity, directory and nested page', () {
      final result = _roundTrip({
        if (version >= 6) ...{'type': 'template', 'fileVersion': version},
        if (version == 7) 'directory': 'Notes' else 'folder': 'Notes',
        'document': {
          if (version != 7 && version != 5) 'fileVersion': version,
          if (version >= 6) 'type': 'document',
          'name': 'Paper',
          'painters': [],
          'content': [
            {'type': version < 5 ? 'paint' : 'pen'},
          ],
        },
      });
      expect(result.type, NoteFileType.template);
      expect(result.name, 'Paper');
      expect(result.getMetadata()!.directory, 'Notes');
      expect(
        result.createDocument().getPage()!.content.single,
        isA<PenElement>(),
      );
    });
  }

  for (final version in [6, 7]) {
    test('v$version standalone and bundled packs retain named assets', () {
      final pack = {
        'name': 'Legacy pack',
        'components': [
          {
            'name': 'Stamp',
            'elements': [
              if (version == 6)
                _label
              else
                {'type': 'svg', 'data': '<svg/>', 'width': 20, 'height': 10},
            ],
          },
        ],
        if (version == 7) ...{
          'styles': [
            {
              'name': 'Heading',
              'spanProperties': {},
              'paragraphProperties': {},
            },
          ],
          'palettes': [
            {
              'name': 'Ink',
              'colors': [_color],
            },
          ],
        },
      };
      final standalone = _roundTrip({
        ...pack,
        'fileVersion': version,
        'type': 'pack',
      });
      final document = _roundTrip({
        'type': 'document',
        'fileVersion': version,
        'painters': [
          {
            'type': 'stamp',
            if (version == 6) ...{
              'pack': 'Legacy pack',
              'component': 0,
            } else
              'component': {'pack': 'Legacy pack', 'name': 'Stamp'},
          },
        ],
        'content': [],
        'packs': [pack],
      });
      final stamp = document.getInfo()!.tools.single as StampTool;
      expect(stamp.component?.name, 'Stamp');
      expect(stamp.component!.item.elements, hasLength(1));
      for (final note in [
        standalone,
        document.getBundledPack('Legacy pack')!,
      ]) {
        expect(note.type, NoteFileType.pack);
        final element = note.getComponent('Stamp')!.elements.single;
        if (version == 6) {
          expect((element as TextElement).area.paragraph.text, 'Legacy');
        } else {
          expect(element, isA<SvgElement>());
          expect(note.getStyle('Heading'), isNotNull);
          expect(
            note.getPalette('Ink')!.colors.single,
            const SRGBColor(_color),
          );
        }
      }
    });
  }
}
