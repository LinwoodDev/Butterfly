import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/settings/data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/file_system.dart';
import '../helpers/mocks.dart';

void main() {
  for (final reset in [false, true]) {
    testWidgets(
      'failed directory ${reset ? 'reset' : 'change'} keeps the current path',
      (tester) async {
        final fileSystem = MockButterflyFileSystem();
        final settings = fileSystem.settingsCubit;
        when(() => settings.stream).thenAnswer((_) => const Stream.empty());
        when(() => settings.state)
            .thenReturn(const ButterflySettings(documentPath: '/missing'));
        final previous = overrideButterflyDirectory;
        overrideButterflyDirectory = '/default';
        addTearDown(() => overrideButterflyDirectory = previous);

        await tester.pumpWidget(
          buildFileSystemTestApp(
            fileSystem: fileSystem,
            child: Builder(
              builder: (context) => reset
                  ? buildDataDirectorySetting(context, settings.state)
                  : TextButton(
                      onPressed: () =>
                          changeDataDirectory(context, path: '/selected'),
                      child: const Text('Select'),
                    ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(reset ? find.byType(IconButton) : find.text('Select'));
        await tester.pumpAndSettle();
        expect(find.text(reset ? '/default' : '/selected'), findsWidgets);
        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle();

        expect(find.text('Error'), findsOneWidget);
        expect(find.text('Report'), findsOneWidget);
        expect(
          find.textContaining('Could not move the data directory'),
          findsOneWidget,
        );
        verifyNever(() => settings.changeDocumentPath(any()));
      },
    );
  }
}
