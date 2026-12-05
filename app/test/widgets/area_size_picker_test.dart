import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/widgets/area_size_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('area dimensions display whole numbers and preserve edits', (
    tester,
  ) async {
    var size = const Size(120, 80.125);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AreaSizePicker(
              width: size.width,
              height: size.height,
              onChanged: (value) => setState(() => size = value),
            ),
          ),
        ),
      ),
    );

    final width = find.widgetWithText(TextField, 'Width');
    final height = find.widgetWithText(TextField, 'Height');
    final widthController = tester.widget<TextField>(width).controller!;
    final heightController = tester.widget<TextField>(height).controller!;
    expect(widthController.text, '120');
    expect(heightController.text, '80.125');

    await tester.enterText(width, '1.25');
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '12',
        selection: TextSelection.collapsed(offset: 1),
      ),
    );
    await tester.pump();
    expect(size, const Size(12, 80.125));
    expect(widthController.text, '12');
    expect(widthController.selection.baseOffset, 1);

    await tester.tap(find.byIcon(Icons.arrow_drop_down));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('HD (1280×720)'));
    await tester.pumpAndSettle();
    expect(widthController.text, '1280');
    expect(heightController.text, '720');
    expect(size, const Size(1280, 720));
  });
}
