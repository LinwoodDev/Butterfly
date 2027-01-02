import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:butterfly/actions/shortcuts.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/dialogs/input.dart';
import 'package:butterfly/dialogs/packs/select.dart';
import 'package:butterfly/settings/home.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keybinder/keybinder.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mocks.dart';

class _FileSystem extends MockButterflyFileSystem {
  final pack = NoteData(Archive())
      .setMetadata(
        const FileMetadata(type: NoteFileType.pack, name: 'Studio erasers'),
      )
      .setToolPreset('soft', EraserTool(name: 'Soft eraser', strokeWidth: 64));

  @override
  Future<Tool?> getToolPreset(PackAssetLocation location) async =>
      location.namespace == 'erasers.bfly'
      ? pack.getToolPreset(location.key)
      : super.getToolPreset(location);

  @override
  String getToolPresetPackName(PackAssetLocation location) =>
      location.namespace == 'erasers.bfly'
      ? getPackDisplayName(pack, location.namespace)
      : super.getToolPresetPackName(location);

  @override
  Future<List<(String, NoteData)>> getCoreAndUserPacks([
    ExternalStorage? storage,
  ]) async => [('erasers.bfly', pack)];
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await keybinder.ready;
  });

  test(
    'settings restore shortcut overrides and preserve legacy imports',
    () async {
      SharedPreferences.setMockInitialValues({'document_path': '/local'});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      addTearDown(keybinder.resetToDefaults);
      const custom = SingleActivator(LogicalKeyboardKey.keyD, control: true);
      final defaults = await cubit.exportSettings();
      await keybinder.updateBinding('label_bold', custom);
      final saved = prefs.getString('keybinder_shortcuts');
      final exported = await cubit.exportSettings();
      expect(jsonDecode(exported), isNot(contains('documentPath')));
      await keybinder.resetToDefaults();
      await cubit.importSettings(exported);
      expect(
        sameShortcut(keybinder.getActivator('label_bold'), custom),
        isTrue,
      );
      expect(prefs.getString('keybinder_shortcuts'), saved);
      await cubit.importSettings('{}');
      expect(
        sameShortcut(keybinder.getActivator('label_bold'), custom),
        isTrue,
      );
      await cubit.importSettings(defaults);
      expect(prefs.containsKey('keybinder_shortcuts'), isFalse);
    },
  );

  test('invalid shortcut data does not partially apply settings', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(prefs);
    addTearDown(cubit.close);
    addTearDown(keybinder.resetToDefaults);
    final initial = cubit.state;
    final input = jsonEncode({
      'touchSensitivity': 2,
      'shortcuts': {
        'label_bold': {'keyId': LogicalKeyboardKey.keyD.keyId},
        'label_italic': {'keyId': 'broken'},
      },
    });
    await expectLater(cubit.importSettings(input), throwsFormatException);
    expect(cubit.state, initial);
    expect(prefs.containsKey('keybinder_shortcuts'), isFalse);
    expect(
      sameShortcut(
        keybinder.getActivator('label_bold'),
        keybinder.getDefinition('label_bold')!.defaultActivator,
      ),
      isTrue,
    );
  });

  Future<SettingsCubit> openInputs(WidgetTester tester, String page) async {
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final cubit = SettingsCubit(await SharedPreferences.getInstance());
    addTearDown(cubit.close);
    await tester.pumpWidget(
      RepositoryProvider<ButterflyFileSystem>.value(
        value: _FileSystem(),
        child: BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            localizationsDelegates: const [
              ...AppLocalizations.localizationsDelegates,
              LeapLocalizations.delegate,
              KeybinderLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: SettingsDetailsPage(id: 'inputs.$page', inView: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  test(
    'keyboard preferences only persist overrides and clear on reset',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      addTearDown(keybinder.resetToDefaults);
      const key = 'keybinder_shortcuts';
      Map saved() => jsonDecode(prefs.getString(key)!) as Map;
      const custom = SingleActivator(LogicalKeyboardKey.keyD, control: true);
      await keybinder.updateBinding('label_bold', custom);
      expect(saved().keys, ['label_bold']);
      expect(saved()['label_bold']['keyId'], custom.trigger.keyId);
      await keybinder.updateBinding(
        'background',
        const SingleActivator(LogicalKeyboardKey.keyF, alt: true),
      );
      await keybinder.resetBinding('label_bold');
      expect(saved().keys, ['background']);
      await keybinder.resetBinding('background');
      expect(prefs.containsKey(key), isFalse);
      await keybinder.updateBinding('label_bold', custom);
      await keybinder.resetToDefaults();
      expect(prefs.containsKey(key), isFalse);
    },
  );

  testWidgets(
    'keyboard settings reject duplicate bindings and reset label shortcuts',
    (tester) async {
      await openInputs(tester, 'keyboard');
      for (final shortcut in keybinder.definitions) {
        expect(
          shortcutConflict(shortcut, shortcut.defaultActivator),
          isNull,
          reason: shortcut.id,
        );
      }
      await tester.scrollUntilVisible(
        find.text('Bold'),
        500,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final bold = find.ancestor(
        of: find.text('Bold'),
        matching: find.byType(KeyRecorderListTile),
      );
      KeyRecorderListTile tile() => tester.widget<KeyRecorderListTile>(bold);
      expect(tile().onReset, isNull);
      tile().onNewKey(
        const SingleActivator(LogicalKeyboardKey.keyS, control: true),
      );
      await tester.pumpAndSettle();
      expect(find.text('Conflict — Save'), findsOneWidget);
      expect(tile().onReset, isNull);
      const custom = SingleActivator(LogicalKeyboardKey.keyD, control: true);
      tile().onNewKey(custom);
      await tester.pumpAndSettle();
      expect(tile().currentActivator, custom);
      tile().onReset!();
      await tester.pumpAndSettle();
      expect(tile().onReset, isNull);
    },
  );

  testWidgets(
    'stylus settings select a preset and switch back to a normal mapping',
    (tester) async {
      final cubit = await openInputs(tester, 'stylus');
      const connection = LocalStorage(name: 'Studio', paths: {'': '/studio'});
      await cubit.addRemote(connection, password: '');
      await cubit.setDefaultRemote(connection.identifier);
      await tester.ensureVisible(find.text('Inverted Stylus'));
      await tester.tap(find.text('Inverted Stylus'));
      await tester.pumpAndSettle();
      expect(find.byType(InputMappingOptions), findsOneWidget);
      await tester.tap(find.byTooltip('Select asset'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SelectPackAssetDialog>(find.byType(SelectPackAssetDialog))
            .storage,
        connection,
      );
      final assetTile = tester.widget<ListTile>(
        find.ancestor(of: find.text('soft'), matching: find.byType(ListTile)),
      );
      expect((assetTile.title as Text).data, 'soft');
      expect((assetTile.subtitle as Text).data, 'Studio erasers');
      await tester.tap(find.text('soft'));
      await tester.pumpAndSettle();
      expect(
        cubit.state.inputConfiguration.invertedPen,
        const InputMapping.preset(PackAssetLocation('erasers.bfly', 'soft')),
      );
      expect(find.text('Soft eraser · Studio erasers'), findsWidgets);
      await tester.tap(
        find.descendant(
          of: find.byType(InputMappingOptions),
          matching: find.text('Active Tool'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        cubit.state.inputConfiguration.invertedPen,
        InputMappingDefault.pen,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(InputMappingOptions),
          matching: find.text('Hand Tool'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        cubit.state.inputConfiguration.invertedPen,
        InputMappingDefault.middleMouse,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('optional mappings can be cleared', (tester) async {
    InputMapping? mapping = InputMappingDefault.leftMouse;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: InputMappingOptions(
            startingValue: mapping,
            allowNone: true,
            onChanged: (value) => mapping = value,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('None'));
    await tester.pumpAndSettle();
    expect(mapping, isNull);
    await tester.tap(find.text('Hand Tool'));
    await tester.pumpAndSettle();
    expect(mapping, InputMappingDefault.middleMouse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'preset selection starts empty and cancelling keeps the current mapping',
    (tester) async {
      InputMapping? mapping = InputMappingDefault.leftMouse;
      await tester.pumpWidget(
        RepositoryProvider<ButterflyFileSystem>.value(
          value: _FileSystem(),
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: InputMappingOptions(
                startingValue: mapping,
                onChanged: (value) => mapping = value,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Select asset'), findsOneWidget);
      expect(find.textContaining('Core.bfly'), findsNothing);
      await tester.tap(find.text('Presets'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SelectPackAssetDialog>(find.byType(SelectPackAssetDialog))
            .selected,
        isNull,
      );
      expect(mapping, InputMappingDefault.leftMouse);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(mapping, InputMappingDefault.leftMouse);
      expect(find.text('Select asset'), findsOneWidget);
      await tester.tap(find.text('Presets'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('soft'));
      await tester.pumpAndSettle();
      expect(
        mapping,
        const InputMapping.preset(PackAssetLocation('erasers.bfly', 'soft')),
      );
      expect(find.text('Soft eraser · Studio erasers'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
