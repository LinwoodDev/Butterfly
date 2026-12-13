import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/settings/home.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/views/files/recent.dart';
import 'package:butterfly/views/files/view.dart';
import 'package:butterfly/views/home/page.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/l10n/leap_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/file_system.dart';
import '../../helpers/mocks.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Butterfly',
      packageName: 'butterfly',
      version: '2.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  Future<SharedPreferences> openHome(
    WidgetTester tester,
    Size size, {
    Map<String, Object> initialPreferences = const {},
    Future<void> Function(ButterflyFileSystem)? populateStorage,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues(initialPreferences);
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsCubit(prefs);
    addTearDown(settings.close);
    final fileSystem = MockButterflyFileSystem(settingsCubit: settings);
    await populateStorage?.call(fileSystem);

    await tester.pumpWidget(
      provideFileSystemTestServices(
        fileSystem: fileSystem,
        child: const MaterialApp(
          home: HomePage(),
          locale: Locale('en'),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            LeapLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return prefs;
  }

  testWidgets('mobile navigation opens Files and Settings and returns home', (
    tester,
  ) async {
    await openHome(tester, const Size(400, 800));
    expect(find.byType(RecentFilesView), findsOneWidget);

    Finder tab(String name) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(name),
    );
    await tester.tap(tab('Files'));
    await tester.pumpAndSettle();
    expect(find.byType(FilesView), findsOneWidget);

    await tester.tap(tab('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byType(FilesView), findsNothing);

    await tester.tap(tab('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(RecentFilesView), findsOneWidget);
  });

  testWidgets(
    'Home reloads the current folder after the editor finishes saving',
    (tester) async {
      await openHome(tester, const Size(1152, 1080));
      final context = tester.element(find.byType(HomePage));
      final fileSystem = context.read<ButterflyFileSystem>();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Location'),
        'notes',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      const path = '/notes/Saved.bfly';
      final saved = find.byKey(const ValueKey(AssetLocation(path: path)));
      expect(saved, findsNothing);
      final note = NoteData(Archive()).setMetadata(
        const FileMetadata(name: 'Saved', type: NoteFileType.document),
      );
      await fileSystem.buildDocumentSystem().updateFile(path, note.toFile());
      fileSystem.notifyDocumentClosed();
      await tester.pumpAndSettle();
      expect(saved, findsOneWidget);
    },
  );

  testWidgets('quickstart shows favorite templates from storage', (
    tester,
  ) async {
    const favorite = FavoriteLocation(path: 'test_template', remote: '');
    await openHome(
      tester,
      const Size(1920, 1080),
      initialPreferences: {
        'favorite_templates': [jsonEncode(favorite.toJson())],
      },
      populateStorage: (fileSystem) async {
        final note = NoteData(Archive()).setMetadata(
          const FileMetadata(
            name: 'Test Template',
            type: NoteFileType.template,
          ),
        );
        await fileSystem.buildTemplateSystem().updateFile(
          'test_template',
          note,
        );
      },
    );

    expect(find.text('Test Template'), findsOneWidget);
  });

  for (final (width, quickstartAboveFiles) in [
    (700.0, true),
    (1920.0, false),
  ]) {
    testWidgets('home positions quickstart relative to files at width $width', (
      tester,
    ) async {
      await openHome(tester, Size(width, 1080));

      final files = tester.getRect(find.byType(FilesView));
      final quickstart = tester.getCenter(
        find.byIcon(PhosphorIconsLight.wrench),
      );
      if (quickstartAboveFiles) {
        expect(quickstart.dy, lessThan(files.top));
      } else {
        expect(quickstart.dx, greaterThan(files.right));
      }
    });
  }

  testWidgets('banner menu changes what can be opened and saves the choice', (
    tester,
  ) async {
    final prefs = await openHome(
      tester,
      const Size(1920, 1080),
      initialPreferences: {
        'banner_visibility': 'onlyOnUpdates',
        'last_version': '1.0.0',
      },
    );

    final whatsNew = find.text("What's new?").hitTestable();
    expect(whatsNew, findsOneWidget);
    await tester.tap(find.byTooltip('Visibility').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Never'));
    await tester.pumpAndSettle();

    expect(whatsNew, findsNothing);
    expect(
      ButterflySettings.fromPrefs(prefs).bannerVisibility,
      BannerVisibility.never,
    );
  });
}
