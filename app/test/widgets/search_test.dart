import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/services/recognition/search_index.dart';
import 'package:butterfly/services/recognition/search_preferences.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/widgets/search.dart';
import 'package:butterfly/widgets/search_options.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart' show Mock, when;
import 'package:shared_preferences/shared_preferences.dart';

class _Bloc extends Mock implements DocumentBloc {}

class _Loaded extends Mock implements DocumentLoaded {}

class _Index extends Fake with ChangeNotifier implements HandwritingIndex {
  @override
  List<IndexedLine> lines = [];
  @override
  bool busy = true, failed = false, noModel = false;
  @override
  int total = 2, completed = 1;
  int requests = 0;
  @override
  void request({bool retry = false}) => requests++;

  void publish(List<IndexedLine> recognized) {
    lines = recognized;
    busy = false;
    notifyListeners();
  }
}

void main() {
  testWidgets(
    'a live handwriting match joins the current search in score order',
    (tester) async {
      final bloc = _Bloc();
      final state = _Loaded();
      final index = _Index();
      final controller = SearchController();
      addTearDown(controller.dispose);
      addTearDown(index.dispose);
      final page = DocumentPage(
        layers: [
          DocumentLayer(content: [MarkdownElement(text: 'Hauptstraße')]),
        ],
      );
      final data = DocumentDefaults.createDocument(page: page);
      final id = data.getPages(true).single;
      final cached = IndexedLine(
        page: id,
        text: 'Stra.e',
        bounds: Rect.zero,
        elementIds: ['a'],
      );
      index.lines = [cached];
      when(() => bloc.state).thenReturn(state);
      when(() => bloc.handwritingIndex).thenReturn(index);
      when(() => state.data).thenReturn(data);
      when(() => state.page).thenReturn(page);
      when(() => state.pageName).thenReturn(id);
      when(() => state.info).thenReturn(data.getInfo()!);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: RepositoryProvider<DocumentBloc>.value(
            value: bloc,
            child: Scaffold(body: SearchButton(controller: controller)),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      expect(index.requests, 0);
      controller.text = 'Straße';
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      // The existing document search runs on a real isolate.
      final exact = find.text('Hauptstraße', findRichText: true);
      for (var i = 0; i < 100 && exact.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      expect(exact, findsOneWidget);
      expect(find.textContaining('Indexing handwriting'), findsOneWidget);
      expect(find.textContaining('83% similar'), findsOneWidget);
      index.publish([
        cached,
        IndexedLine(
          page: id,
          text: 'Die Straße',
          bounds: Rect.zero,
          elementIds: ['b'],
        ),
      ]);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Die Straße', findRichText: true)).dy,
        lessThan(tester.getTopLeft(find.text('Stra.e', findRichText: true)).dy),
      );
      index.publish([]);
      await tester.pumpAndSettle();
      expect(find.textContaining('83% similar'), findsNothing);
      expect(exact, findsOneWidget);
      expect(index.requests, 1);
      controller.closeView(null);
      await tester.pumpAndSettle();
    },
  );

  testWidgets('a cancelled filter change leaves the active search untouched', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = SearchPreferences.instance;
    final previous = preferences.value;
    addTearDown(() => preferences.value = previous);
    preferences.value = const SearchOptions(mode: IndexMode.automatic);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showSearchOptions(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    Future<void> tap(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tap('Open');
    await tap('Search handwriting');
    await tap('Match similar spellings');
    expect(find.text('Error tolerance'), findsNothing);
    await tap('Cancel');
    expect(preferences.value.mode, IndexMode.automatic);
    expect(preferences.value.fuzzy, isTrue);
    await tap('Open');
    await tap('Ignore accents (año = ano)');
    await tap('Include typed text in fuzzy search');
    await tap('Automatic');
    await tester.tap(find.text('20%').last);
    await tester.pumpAndSettle();
    await tap('OK');
    expect(preferences.value.tolerancePercent, 20);
    expect(preferences.value.allText, isTrue);
    expect(preferences.value.ignoreAccents, isTrue);
    expect(preferences.value.mode, IndexMode.automatic);
  });
}
