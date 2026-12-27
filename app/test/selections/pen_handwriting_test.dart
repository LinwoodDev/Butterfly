import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly/widgets/pen_handwriting.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/recognition.dart';

Future<void> _open(
  WidgetTester tester,
  List<PenTool> pens,
  RecognitionModelStore store,
) async {
  await tester.pumpRecognition(
    body: SingleChildScrollView(
      child: StatefulBuilder(
        builder: (_, setState) => PenHandwritingOptions(
          selected: pens,
          store: store,
          onChanged: (tools) => setState(() => pens.setAll(0, tools)),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('enabling a mixed selection preserves per-pen settings', (
    tester,
  ) async {
    final store = MockModelStore([]);
    const options = HandwritingConversion(delay: 5, usePenColor: false);
    final pens = [
      PenTool(shapeDetectionEnabled: true),
      PenTool(handwriting: options),
    ];
    await _open(tester, pens, store);
    verifyNever(store.list);
    final toggle = find.text('Automatically convert handwriting to text');
    await tester.tapAndSettle(toggle);
    expect(pens.first.handwriting, const HandwritingConversion());
    expect(pens.last.handwriting, options);

    await tester.tapAndSettle(find.text('Review before converting'));
    expect(pens.first.handwriting, const HandwritingConversion(confirm: true));
    expect(pens.last.handwriting, options.copyWith(confirm: true));
    await tester.tapAndSettle(toggle);
    expect(pens.every((pen) => pen.handwriting == null), isTrue);
    expect(pens.first.shapeDetectionEnabled, isTrue);
  });

  testWidgets('a missing model stays pinned until explicitly changed', (
    tester,
  ) async {
    final models = <InstalledModel>[];
    final store = MockModelStore(models);
    final pens = [
      PenTool(handwriting: const HandwritingConversion(modelId: 'other')),
    ];
    await _open(tester, pens, store);
    expect(
      find.text('Install a handwriting model to convert pen strokes.'),
      findsOneWidget,
    );
    models.add(localModel);
    RecognitionModelStore.changes.value++;
    await tester.pumpAndSettle();
    expect(
      find.text('This model is not installed on this device.'),
      findsOneWidget,
    );
    expect(pens.single.handwriting!.modelId, 'other');
    await tester.tapAndSettle(find.byType(DropdownButton<String>));
    await tester.tapAndSettle(find.text('Local').last);
    expect(pens.single.handwriting!.modelId, 'local');
    await tester.tapAndSettle(find.byType(DropdownButton<String>));
    await tester.tapAndSettle(find.text('Device default').last);
    expect(pens.single.handwriting!.modelId, isNull);
  });
}
