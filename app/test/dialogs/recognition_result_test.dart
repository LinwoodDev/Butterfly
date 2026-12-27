import 'package:butterfly/dialogs/recognition/result.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/recognition.dart';

void main() {
  late MockModelStore store;
  late Future<RecognitionResult?> result;
  bool fail = false;

  setUp(() {
    fail = false;
    store = MockModelStore([
      for (final name in ['English', 'Deutsch'])
        InstalledModel(id: name, name: name, size: 12, languages: []),
    ]);
    when(() => store.setDefault('Deutsch')).thenAnswer((_) async {});
    when(() => store.load(any())).thenAnswer((call) async {
      if (fail) throw const FormatException();
      return (
        profile: HandwritingModel(
          vocabulary: ['', 'a'],
          languages: [call.positionalArguments.single as String],
          height: 2,
          maxWidth: 32,
        ),
        weights: Uint8List(0),
      );
    });
  });

  Future<void> open(
    WidgetTester tester, {
    bool editable = true,
    Size? size,
  }) async {
    final context = await tester.pumpRecognition(size: size);
    result = showDialog<RecognitionResult>(
      context: context,
      builder: (_) => RecognitionDialog(
        store: store,
        selection: InkSelection([]),
        editable: editable,
        recognize: (ink, model, {cancelled}) async =>
            model.profile.languages.single == 'English' ? 'Hello' : 'Hallo',
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('empty store offers model management without insertion', (
    tester,
  ) async {
    store = MockModelStore([]);
    await open(tester);
    expect(find.text('Manage models'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Insert'), findsNothing);
  });

  testWidgets('switch model, correct result and replace on a small screen', (
    tester,
  ) async {
    await open(tester, size: const Size(320, 480));
    expect(find.text('Hello'), findsOneWidget);
    await tester.tapAndSettle(find.text('English'));
    await tester.tapAndSettle(find.text('Deutsch').last);
    verify(() => store.setDefault('Deutsch')).called(1);
    expect(find.text('Hallo'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextField), 'Hallo Welt!');
    await tester.pumpAndSettle();
    await tester.tapAndSettle(find.byType(Checkbox));
    await tester.tapAndSettle(find.text('Replace'));
    expect(await result, (text: 'Hallo Welt!', replace: true));
  });

  testWidgets('failed model can be retried without modifying original ink', (
    tester,
  ) async {
    fail = true;
    await open(tester);
    expect(find.text('Insert'), findsNothing);
    fail = false;
    await tester.tapAndSettle(find.text('Recognize again'));
    await tester.tapAndSettle(find.text('Insert'));
    expect(await result, (text: 'Hello', replace: false));
  });

  testWidgets('read-only selection permits copying only', (tester) async {
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = call.arguments['text'];
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await open(tester, editable: false);
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Insert'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    await tester.enterText(find.byType(TextField), 'مرحبا 12!');
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).textDirection,
      TextDirection.rtl,
    );
    await tester.tapAndSettle(find.text('Copy'));
    expect(copied, 'مرحبا 12!');
    expect(await result, isNull);
    expect(find.byType(RecognitionDialog), findsNothing);
  });
}
