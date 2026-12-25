import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/dialogs/background/dialog.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Bloc extends Mock implements DocumentBloc {}

class _State extends Mock implements DocumentLoaded {}

void main() {
  for (final size in [const Size(320, 640), const Size(360, 800)]) {
    testWidgets('dark background labels fit at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bloc = _Bloc();
      final state = _State();
      when(() => bloc.state).thenReturn(state);
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => state.page).thenReturn(const DocumentPage());
      await tester.pumpWidget(
        BlocProvider<DocumentBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: ThemeData.dark(),
            localizationsDelegates: const [
              ...AppLocalizations.localizationsDelegates,
              LeapLocalizations.delegate,
            ],
            home: const Scaffold(body: BackgroundDialog()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final label in ['Ruled simple dark', 'Quad simple dark']) {
        final text = find.text(label);
        await tester.scrollUntilVisible(
          text,
          80,
          scrollable: find.descendant(
            of: find.byType(GridView),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pumpAndSettle();
        final card = find.ancestor(of: text, matching: find.byType(Card)).first;
        expect(
          tester.getRect(card).contains(tester.getBottomLeft(text)),
          isTrue,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
