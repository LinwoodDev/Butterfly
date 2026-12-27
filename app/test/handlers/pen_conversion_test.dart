import 'dart:async';

import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/handlers/pen_conversion.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/recognition.dart';

class _Bloc extends Fake implements DocumentBloc {
  @override
  final bool isClosed = false;
  @override
  final InkState state;
  final events = <DocumentEvent>[];

  _Bloc(List<PenElement> strokes) : state = InkState(strokes);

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
  late FakeRecognizer recognition;
  final requests = <Completer<String>>[];
  late PenConversion conversion;

  Future<BuildContext> open(WidgetTester tester) async {
    bloc = _Bloc([first, second]);
    requests.clear();
    recognition = FakeRecognizer((_) {
      final result = Completer<String>();
      requests.add(result);
      return result.future;
    });
    conversion = PenConversion(MockModelStore(), recognition: recognition);
    addTearDown(conversion.cancel);
    return tester.pumpRecognition();
  }

  testWidgets(
    'resuming a line discards a pending result and retries both strokes after the pause',
    (tester) async {
      final context = await open(tester);
      conversion.submit(context, bloc, [first], options);
      await tester.pump(delay);
      conversion.pause();
      requests.single.complete('stale');
      await tester.pump(delay);
      expect(bloc.events, isEmpty);
      conversion.submit(context, bloc, [second], options);
      await tester.pump(const Duration(milliseconds: 999));
      expect(requests, hasLength(1));
      await tester.pump(const Duration(milliseconds: 1));
      requests.last.complete('full');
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
      requests.single.complete('stale');
      await tester.pump(delay);
      requests.last.complete('new');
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
      expect(recognition.prepared, 0);
      expect(bloc.events, isEmpty);
      expect(
        find.text(AppLocalizations.of(context).missingHandwritingModel),
        findsOneWidget,
      );
    },
  );
}
