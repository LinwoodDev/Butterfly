import 'package:butterfly/dialogs/recognition/pen_review.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('review preserves line positions and discards cancelled edits', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(),
      ),
    );
    final ink = InkSelection([
      for (final y in [0.0, 60.0])
        PenRenderer(
          PenElement(points: [PathPoint(0, y), PathPoint(40, y + 20)]),
        ),
    ]);
    Future<List<String>?> open() => reviewPenHandwriting(
      tester.element(find.byType(Scaffold)),
      ink,
      const ['hey', 'schoi'],
    );

    final first = open();
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, '');
    await tester.enterText(fields.last, 'schoki');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Convert to text'));
    await tester.pumpAndSettle();
    expect(await first, ['', 'schoki']);

    final second = open();
    await tester.pumpAndSettle();
    await tester.enterText(fields.first, 'test');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await second, isNull);
  });
}
