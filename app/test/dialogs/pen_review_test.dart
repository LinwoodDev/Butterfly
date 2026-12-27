import 'package:butterfly/dialogs/recognition/pen_review.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/recognition.dart';

void main() {
  testWidgets('review preserves line positions and discards cancelled edits', (
    tester,
  ) async {
    final context = await tester.pumpRecognition(size: const Size(320, 480));
    final ink = InkSelection([
      for (final y in [0.0, 60.0])
        PenRenderer(
          PenElement(points: [PathPoint(0, y), PathPoint(40, y + 20)]),
        ),
    ]);
    Future<List<String>?> open() =>
        reviewPenHandwriting(context, ink, const ['hey', 'مرحبا 12']);

    final first = open();
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    final inputs = tester.widgetList<EditableText>(find.byType(EditableText));
    expect(inputs.map((input) => input.textDirection), [
      TextDirection.ltr,
      TextDirection.rtl,
    ]);
    await tester.enterText(fields.first, '');
    await tester.enterText(fields.last, 'schoki');
    await tester.pumpAndSettle();
    await tester.tapAndSettle(find.text('Convert to text'));
    expect(await first, ['', 'schoki']);

    final second = open();
    await tester.pumpAndSettle();
    await tester.enterText(fields.first, 'test');
    await tester.tapAndSettle(find.text('Cancel'));
    expect(await second, isNull);
  });
}
