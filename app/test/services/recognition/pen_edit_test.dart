import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/recognition/edit.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_text.dart' as text;
import 'package:dart_leap/dart_leap.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/recognition.dart';

text.DefinedParagraphProperty _style(TextElement label) =>
    label.area.paragraph.property as text.DefinedParagraphProperty;

void main() {
  const color = SRGBColor(0xff104060);
  final first = PenElement(
    id: 'a',
    collection: 'journal',
    property: const PenProperty(paint: ElementPaint.solid(color: color)),
    points: const [PathPoint(10, 10), PathPoint(20, 35)],
  );
  final second = first.copyWith(
    id: 'b',
    points: const [PathPoint(30, 80), PathPoint(40, 100)],
  );
  final ink = InkSelection([
    PenRenderer(first, 'notes'),
    PenRenderer(second, 'notes'),
  ]);
  final state = InkState([first, second]);

  test('unrecognized lines remain ink in the replacement event', () {
    final event = penRecognitionEdit(
      state,
      ink,
      ['First', '  '],
      const HandwritingConversion(style: .bold),
      'notes',
    ) as ElementsChanged;
    expect(event.elements.keys, ['a']);
    final label = event.elements['a']!.single as TextElement;
    expect(label.collection, first.collection);
    expect(label.foreground, color);
    expect(_style(label).span.fontWeight, text.kFontWeightBold);
  });

  test(
    'keep mode appends styled lines below the entire batch on its layer',
    () {
      final event = penRecognitionEdit(
        state,
        ink,
        ['First', 'مرحبا 12!'],
        const HandwritingConversion(
          keepOriginal: true,
          fontSize: 48,
          usePenColor: false,
          style: .italic,
        ),
        'notes',
      ) as ElementsCreated;
      expect(event.layer, 'notes');
      final labels = event.elements.cast<TextElement>();
      expect(labels.map((label) => label.text), ['First', 'مرحبا 12!']);
      expect(labels.map((label) => _style(label).alignment), [
        text.HorizontalAlignment.left,
        text.HorizontalAlignment.right,
      ]);
      expect(labels.first.position.y, greaterThan(ink.bounds.bottom));
      expect(labels.last.position.y, greaterThan(labels.first.position.y + 48));
      expect(labels.last.position.x, ink.lines.last.bounds.left);
      expect(labels.last.foreground, SRGBColor.black);
      expect(_style(labels.last).span.size, 48);
      expect(_style(labels.last).span.italic, isTrue);
    },
  );

  test('rejects stale batches even if only adding text', () {
    for (final stale in [
      InkState([first]),
      InkState([first, second.copyWith(rotation: 35)]),
      InkState([first, second], layer: 'other'),
    ]) {
      for (final keep in [false, true]) {
        expect(
          recognitionEdit(stale, ink, (text: 'First\nSecond', replace: !keep)),
          isNull,
        );
        expect(
          penRecognitionEdit(
            stale,
            ink,
            ['First', 'Second'],
            HandwritingConversion(keepOriginal: keep),
            'notes',
          ),
          isNull,
        );
      }
    }
  });
}
