import 'dart:async';
import 'dart:typed_data';

import 'package:butterfly/dialogs/recognition/models.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_sysapi/lw_sysapi.dart' show SelectedFile;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/recognition.dart';

Future<void> _open(
  WidgetTester tester,
  RecognitionModelStore store, {
  SelectedFile? file,
  Size? size,
}) async {
  await tester.pumpRecognition(
    size: size,
    body: RecognitionModelsDialog(store: store, pickModel: (_) async => file),
  );
}

void main() {
  testWidgets('a file is imported only after confirming the trust prompt', (
    tester,
  ) async {
    final models = <InstalledModel>[];
    final store = MockModelStore(models);
    final writing = Completer<void>();
    final bytes = Uint8List(1);
    final file = SelectedFile(name: 'Local.bfly', read: () async => bytes);
    when(() => store.importModel(bytes, transferOwnership: true))
        .thenAnswer((_) async {
          await writing.future;
          models.add(localModel);
          return localModel;
        });
    await _open(tester, store, file: file);
    await tester.tapAndSettle(find.text('Import model'));
    expect(find.textContaining('Local.bfly'), findsOneWidget);
    await tester.tapAndSettle(find.text('Cancel'));
    verifyNever(() => store.importModel(bytes, transferOwnership: true));
    await tester.tapAndSettle(find.text('Import model'));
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
    final store = MockModelStore(models);
    when(() => store.setDefault('Two')).thenAnswer((_) async {
      models.insert(0, models.removeLast());
    });
    when(() => store.delete('Two')).thenAnswer((_) async {
      models.removeWhere((model) => model.id == 'Two');
    });

    await _open(tester, store, size: const Size(360, 680));
    expect(find.text('de, en · MIT · 1.5 MB'), findsNWidgets(2));
    await tester.tapAndSettle(find.text('Two'));
    verify(() => store.setDefault('Two')).called(1);
    await tester.tapAndSettle(find.byTooltip('Delete').first);
    verifyNever(() => store.delete(any()));
    await tester.tapAndSettle(find.text('Yes'));
    expect(find.text('Two'), findsNothing);
    expect(find.text('One'), findsOneWidget);
  });

  testWidgets('refresh recovers from unavailable model storage', (
    tester,
  ) async {
    final store = MockModelStore();
    when(store.list).thenThrow(StateError('Read failed'));
    await _open(tester, store);
    expect(find.text('Refresh'), findsOneWidget);
    when(store.list).thenAnswer((_) async => []);
    await tester.tapAndSettle(find.text('Refresh'));
    expect(find.text('Refresh'), findsNothing);
    expect(find.text('Import model'), findsOneWidget);
  });
}
