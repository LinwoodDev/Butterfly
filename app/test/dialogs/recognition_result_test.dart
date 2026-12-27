import 'package:butterfly/dialogs/recognition/result.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Store extends Fake implements RecognitionModelStore {
  String? selected = 'English';
  bool fail = false;

  @override
  Future<List<InstalledModel>> list() async => [
    if (selected != null)
      for (final name in ['English', 'Deutsch'])
        InstalledModel(id: name, name: name, size: 12, languages: []),
  ];

  @override
  Future<void> setDefault(String id) async => selected = id;

  @override
  Future<LoadedModel> load(String id) async {
    if (fail) throw const FormatException();
    return (
      profile: const HandwritingModel(
        vocabulary: ['', 'a'],
        height: 2,
        maxWidth: 32,
      ),
      weights: Uint8List(0),
    );
  }
}

void main() {
  late _Store store;
  RecognitionResult? result;

  setUp(() {
    store = _Store();
    result = null;
  });

  Future<void> open(WidgetTester tester, {bool editable = true}) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showDialog<RecognitionResult>(
                  context: context,
                  builder: (_) => RecognitionDialog(
                    store: store,
                    selection: InkSelection([]),
                    editable: editable,
                    recognize: (ink, model, {cancelled}) async =>
                        store.selected == 'English' ? 'Hello' : 'Hallo',
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('empty store offers model management without insertion', (
    tester,
  ) async {
    store.selected = null;
    await open(tester);
    expect(find.text('Manage models'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Insert'), findsNothing);
  });

  testWidgets('switch model, correct result and replace on a small screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await open(tester);
    expect(find.text('Hello'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deutsch').last);
    await tester.pumpAndSettle();
    expect(store.selected, 'Deutsch');
    expect(find.text('Hallo'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextField), 'Hallo Welt!');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Replace'));
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();
    expect(result, (text: 'Hallo Welt!', replace: true));
  });

  testWidgets('failed model can be retried without modifying original ink', (
    tester,
  ) async {
    store.fail = true;
    await open(tester);
    expect(find.text('Insert'), findsNothing);
    store.fail = false;
    await tester.tap(find.text('Recognize again'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Insert'));
    await tester.tap(find.text('Insert'));
    await tester.pumpAndSettle();
    expect(result, (text: 'Hello', replace: false));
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
    await tester.enterText(find.byType(TextField), 'Hello!');
    await tester.ensureVisible(find.text('Copy'));
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(copied, 'Hello!');
    expect(result, isNull);
    expect(find.byType(RecognitionDialog), findsNothing);
  });
}
