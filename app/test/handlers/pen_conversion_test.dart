import 'dart:async';

import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/handlers/pen_conversion.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly/services/recognition/recognition.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Store extends Fake implements RecognitionModelStore {
  @override
  Future<List<InstalledModel>> list() async => const [
    InstalledModel(id: 'local', name: 'Local', languages: [], size: 12),
  ];
}

class _Recognizer extends Fake implements BackgroundRecognition {
  final requests = <Completer<String>>[];
  final prepared = <String>[];

  @override
  Future<HandwritingModel> prepare(String modelId) async {
    prepared.add(modelId);
    return const HandwritingModel(
      profile: 'ctc-strokes-v1',
      vocabulary: ['', 'a'],
      height: 1,
      maxWidth: 1024,
    );
  }

  @override
  Future<String> recognize(InkLine line) {
    final result = Completer<String>();
    requests.add(result);
    return result.future;
  }

  @override
  void close() {}
}

class _State extends Fake implements DocumentLoadSuccess {
  @override
  final String pageName = 'page';
  @override
  final String currentLayer = 'notes';
  @override
  final String currentCollection = '';
  @override
  final DocumentPage page;

  _State(List<PenElement> strokes)
    : page = DocumentPage(
        layers: [DocumentLayer(id: 'notes', content: strokes)],
      );
}

class _Bloc extends Fake implements DocumentBloc {
  @override
  final bool isClosed = false;
  @override
  final _State state;
  final events = <DocumentEvent>[];

  _Bloc(List<PenElement> strokes) : state = _State(strokes);

  @override
  void add(DocumentEvent event) => events.add(event);
}

void main() {
  const options = HandwritingConversion(delay: 1);
  const delay = Duration(seconds: 1);
  final first = PenElement(
    id: 'a',
    points: const [PathPoint(10, 10), PathPoint(20, 35)],
  );
  final second = first.copyWith(
    id: 'b',
    points: const [PathPoint(30, 10), PathPoint(40, 35)],
  );
  late _Bloc bloc;
  late _Recognizer recognition;
  late PenConversion conversion;

  Future<BuildContext> open(WidgetTester tester) async {
    bloc = _Bloc([first, second]);
    recognition = _Recognizer();
    conversion = PenConversion(_Store(), recognition: recognition);
    addTearDown(conversion.cancel);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: SizedBox.shrink()),
      ),
    );
    return tester.element(find.byType(Scaffold));
  }

  testWidgets(
    'resuming a line discards a pending result and retries both strokes after the pause',
    (tester) async {
      final context = await open(tester);
      conversion.submit(context, bloc, [first], options);
      await tester.pump(delay);
      conversion.pause();
      recognition.requests.single.complete('stale');
      await tester.pump(delay);
      expect(bloc.events, isEmpty);
      conversion.submit(context, bloc, [second], options);
      await tester.pump(const Duration(milliseconds: 999));
      expect(recognition.requests, hasLength(1));
      await tester.pump(const Duration(milliseconds: 1));
      recognition.requests.last.complete('full');
      await tester.pump();
      final edit = bloc.events.single as ElementsChanged;
      expect(edit.elements.keys, unorderedEquals(['a', 'b']));
      expect((edit.elements['a']!.single as TextElement).text, 'full');
      expect(edit.elements['b'], isEmpty);
    },
  );

  testWidgets(
    'cancel forgets unfinished strokes even when recognition completes late',
    (tester) async {
      final context = await open(tester);
      conversion.submit(context, bloc, [first], options);
      await tester.pump(delay);
      conversion.cancel();
      conversion.submit(context, bloc, [second], options);
      recognition.requests.single.complete('stale');
      await tester.pump(delay);
      recognition.requests.last.complete('new');
      await tester.pump();
      final edit = bloc.events.single as ElementsChanged;
      expect(edit.elements.keys, ['b']);
    },
  );

  testWidgets(
    'a missing pinned model never falls back to another installed model',
    (tester) async {
      final context = await open(tester);
      conversion.submit(context, bloc, [
        first,
      ], options.copyWith(modelId: 'missing'));
      await tester.pump(delay);
      expect(recognition.prepared, isEmpty);
      expect(bloc.events, isEmpty);
      expect(
        find.text(AppLocalizations.of(context).missingHandwritingModel),
        findsOneWidget,
      );
    },
  );
}
