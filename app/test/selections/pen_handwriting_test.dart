import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/widgets/pen_handwriting.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Store extends Mock implements RecognitionModelStore {}

Future<void> _open(
  WidgetTester tester,
  List<PenTool> pens,
  _Store store,
) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        LeapLocalizations.delegate,
      ],
      home: Scaffold(
        body: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (_, setState) => PenHandwritingOptions(
              selected: pens,
              store: store,
              onChanged: (tools) => setState(() => pens.setAll(0, tools)),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('enabling a mixed selection preserves per-pen settings', (
    tester,
  ) async {
    final store = _Store();
    when(store.list).thenAnswer((_) async => []);
    const options = HandwritingConversion(delay: 5, usePenColor: false);
    final pens = [
      PenTool(shapeDetectionEnabled: true),
      PenTool(handwriting: options),
    ];
    await _open(tester, pens, store);
    verifyNever(store.list);
    final toggle = find.text('Automatically convert handwriting to text');
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(pens.first.handwriting, const HandwritingConversion());
    expect(pens.last.handwriting, options);

    await tester.tap(find.text('Review before converting'));
    await tester.pumpAndSettle();
    expect(pens.first.handwriting, const HandwritingConversion(confirm: true));
    expect(pens.last.handwriting, options.copyWith(confirm: true));
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(pens.every((pen) => pen.handwriting == null), isTrue);
    expect(pens.first.shapeDetectionEnabled, isTrue);
  });

  testWidgets('a missing model stays pinned until explicitly changed', (
    tester,
  ) async {
    final store = _Store();
    const local = InstalledModel(
      id: 'local',
      name: 'Local',
      languages: [],
      size: 12,
    );
    final models = <InstalledModel>[];
    when(store.list).thenAnswer((_) async => models.toList());
    final pens = [
      PenTool(handwriting: const HandwritingConversion(modelId: 'other')),
    ];
    await _open(tester, pens, store);
    expect(
      find.text('Install a handwriting model to convert pen strokes.'),
      findsOneWidget,
    );
    models.add(local);
    RecognitionModelStore.changes.value++;
    await tester.pumpAndSettle();
    expect(
      find.text('This model is not installed on this device.'),
      findsOneWidget,
    );
    expect(pens.single.handwriting!.modelId, 'other');
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Local').last);
    await tester.pumpAndSettle();
    expect(pens.single.handwriting!.modelId, 'local');
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Device default').last);
    await tester.pumpAndSettle();
    expect(pens.single.handwriting!.modelId, isNull);
  });
}
