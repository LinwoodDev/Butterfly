import 'dart:async';
import 'dart:typed_data';

import 'package:butterfly/dialogs/recognition/models.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_sysapi/lw_sysapi.dart' show SelectedFile;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Store extends Mock implements RecognitionModelStore {}

Future<void> _open(
  WidgetTester tester,
  RecognitionModelStore store, {
  SelectedFile? file,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: RecognitionModelsDialog(
          store: store,
          pickModel: (_) async => file,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a file is imported only after confirming the trust prompt', (
    tester,
  ) async {
    final store = _Store();
    final models = <InstalledModel>[];
    final writing = Completer<void>();
    final bytes = Uint8List(1);
    final file = SelectedFile(name: 'Local.bfly', read: () async => bytes);
    when(store.list).thenAnswer((_) async => models.toList());
    when(() => store.importModel(bytes, transferOwnership: true))
        .thenAnswer((_) async {
          await writing.future;
          const model = InstalledModel(
            id: 'id',
            name: 'Local',
            size: 9000000,
            languages: [],
          );
          models.add(model);
          return model;
        });
    await _open(tester, store, file: file);
    await tester.tap(find.text('Import model'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Local.bfly'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => store.importModel(bytes, transferOwnership: true));
    await tester.tap(find.text('Import model'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final dialog = tester.element(find.byType(RecognitionModelsDialog));
    expect(ModalRoute.of(dialog)!.popDisposition, RoutePopDisposition.doNotPop);
    writing.complete();
    await tester.pumpAndSettle();
    expect(
      ModalRoute.of(dialog)!.popDisposition,
      isNot(RoutePopDisposition.doNotPop),
    );
    verify(() => store.importModel(bytes, transferOwnership: true)).called(1);
    expect(find.text('Local'), findsOneWidget);
  });

  testWidgets('models can be selected and removed after confirmation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final models = [
      for (final name in ['One', 'Two'])
        InstalledModel(
          id: name,
          name: name,
          size: 1500000,
          languages: ['de', 'en'],
          license: 'MIT',
        ),
    ];
    final store = _Store();
    when(store.list).thenAnswer((_) async => models.toList());
    when(() => store.setDefault('Two')).thenAnswer((_) async {
      models.insert(0, models.removeLast());
    });
    when(() => store.delete('Two')).thenAnswer((_) async {
      models.removeWhere((model) => model.id == 'Two');
    });

    await _open(tester, store);
    expect(find.text('de, en · MIT · 1.5 MB'), findsNWidgets(2));
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    verify(() => store.setDefault('Two')).called(1);
    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    verifyNever(() => store.delete(any()));
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsNothing);
    expect(find.text('One'), findsOneWidget);
  });

  testWidgets('refresh recovers from unavailable model storage', (
    tester,
  ) async {
    final store = _Store();
    when(store.list).thenThrow(StateError('Read failed'));
    await _open(tester, store);
    expect(find.text('Refresh'), findsOneWidget);
    when(store.list).thenAnswer((_) async => []);
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expect(find.text('Refresh'), findsNothing);
    expect(find.text('Import model'), findsOneWidget);
  });
}
