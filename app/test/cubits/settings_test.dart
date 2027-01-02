import 'dart:typed_data';

import 'package:butterfly/api/device_memory.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/helpers/actual_size.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'automatic image cache accounts for reserved RAM and caps at 512 MiB',
    () {
      for (final (ram, expected) in <(int?, int)>[
        (null, 128),
        (4096, 128),
        (5600, 192),
        (7600, 256),
        (11600, 384),
        (15100, 512),
        (65536, 512),
      ]) {
        expect(
          DeviceMemory.imageCacheMiBForRam(ram),
          expected,
          reason: 'RAM in MiB: $ram',
        );
      }
    },
  );

  group('input preset mappings', () {
    test(
      'preserves legacy mappings and stores only preset locations',
      () async {
        SharedPreferences.setMockInitialValues({
          'input_configuration':
              '{"invertedPen":3,"leftMouse":-2,"backMouse":null}',
        });
        final prefs = await SharedPreferences.getInstance();
        final cubit = SettingsCubit(prefs);
        addTearDown(cubit.close);
        expect(
          cubit.state.inputConfiguration.invertedPen,
          const InputMapping(3),
        );
        expect(
          cubit.state.inputConfiguration.leftMouse,
          InputMappingDefault.leftMouse,
        );
        expect(cubit.state.inputConfiguration.backMouse, isNull);
        const mapping = InputMapping.preset(
          PackAssetLocation('erasers.bfly', 'Soft eraser'),
        );
        await cubit.changeInputConfiguration(
          cubit.state.inputConfiguration.copyWith(
            invertedPen: mapping,
            backMouse: mapping,
            holdShortcuts: [HoldShortcut(keyId: 42, mapping: mapping)],
          ),
        );
        expect(mapping.toJson(), {
          'namespace': 'erasers.bfly',
          'key': 'Soft eraser',
        });
        final restored = ButterflySettings.fromPrefs(prefs).inputConfiguration;
        expect(restored.invertedPen, mapping);
        expect(restored.backMouse, mapping);
        expect(restored.holdShortcuts.single.mapping, mapping);
        expect(restored.getShortcuts(), contains(mapping));
        expect(mapping.getCategory(), InputMappingCategory.preset);
        expect(mapping.getToolPositionIndex(), isNull);
        expect(mapping.getToolDisplayPosition(), isNull);
        expect(const InputMapping(3).toJson(), 3);
        expect(const InputMapping(3).getToolDisplayPosition(), 4);
      },
    );

    test('migrates numbered core preset mappings and favorites', () async {
      SharedPreferences.setMockInitialValues({
        'input_configuration':
            '{"invertedPen":{"namespace":"Core.bfly","key":"core-7"}}',
        'favorite_tools': ['{"namespace":"Core.bfly","key":"core-3"}'],
      });
      final prefs = await SharedPreferences.getInstance();
      final settings = ButterflySettings.fromPrefs(prefs);
      expect(
        settings.inputConfiguration.invertedPen,
        InputMappingDefault.invertedPen,
      );
      expect(settings.favoriteTools, [
        const PackAssetLocation(kCorePackFileName, 'pen'),
      ]);
      expect(
        () => InputMapping.fromUIData(InputMappingCategory.preset),
        throwsArgumentError,
      );
    });

    test('defaults inverted stylus to a preset', () {
      final config = InputConfiguration.fromJson({});
      expect(config.invertedPen, InputMappingDefault.invertedPen);
      expect(config.invertedPen.getCategory(), InputMappingCategory.preset);
    });
  });

  group('display calibration', () {
    test('persists per display, preserves legacy sizing and resets', () async {
      SharedPreferences.setMockInitialValues({
        'display_calibrations': '{"old-display":5}',
      });
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      expect(cubit.state.useCalibratedZoom, isFalse);
      final legacyZoom = cubit.state.getDisplayCalibration('old-display');
      expect(legacyZoom, closeTo(5 * 25.4 / 96, 1e-9));
      await cubit.changeDisplayCalibration('display-1', 5);
      await cubit.changeDisplayCalibration('display-2', 2.5);
      await cubit.changeUseCalibratedZoom(true);
      final saved = ButterflySettings.fromPrefs(prefs);
      expect(saved.useCalibratedZoom, isTrue);
      expect(saved.getDisplayCalibration('display-1'), 5);
      expect(saved.getDisplayCalibration('display-2'), 2.5);
      expect(saved.getDisplayCalibration('display-3'), isNull);
      await cubit.changeDisplayCalibration('display-1', null);
      expect(cubit.state.getDisplayCalibration('display-1'), isNull);
      expect(cubit.state.getDisplayCalibration('display-2'), 2.5);
      expect(cubit.state.getDisplayCalibration('old-display'), legacyZoom);
    });

    test('ignores malformed preferences and invalid values', () async {
      SharedPreferences.setMockInitialValues({
        'display_calibrations': '{broken',
        'use_calibrated_zoom': 'invalid',
      });
      final prefs = await SharedPreferences.getInstance();
      final defaults = ButterflySettings.fromPrefs(prefs);
      expect(defaults.getDisplayCalibration('display'), isNull);
      expect(defaults.useCalibratedZoom, isFalse);
      await prefs.setString(
        'display_calibrations',
        '{"zero":0,"text":"5","huge":100,"ok":5}',
      );
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      for (final key in ['zero', 'text', 'huge']) {
        expect(cubit.state.getDisplayCalibration(key), isNull);
      }
      for (final invalid in [0.0, -1.0, double.nan, double.infinity, 11.0]) {
        expect(
          () => cubit.changeDisplayCalibration('ok', invalid),
          throwsArgumentError,
        );
      }
      expect(
        cubit.state.getDisplayCalibration('ok'),
        5 / kCanvasUnitsPerMillimeter,
      );
    });
  });

  group('camera controls visibility', () {
    test(
      'preserves hidden controls from legacy preferences and JSON',
      () async {
        SharedPreferences.setMockInitialValues({'zoom_enabled': false});
        final prefs = await SharedPreferences.getInstance();
        expect(
          ButterflySettings.fromPrefs(prefs).cameraControlsVisibility,
          CameraControlsVisibility.hidden,
        );
        expect(
          ButterflySettings.fromJson({'zoomEnabled': false})
              .cameraControlsVisibility,
          CameraControlsVisibility.hidden,
        );
      },
    );

    test('persists each mode and removes the legacy preference', () async {
      SharedPreferences.setMockInitialValues({'zoom_enabled': false});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      for (final mode in CameraControlsVisibility.values) {
        await cubit.changeCameraControlsVisibility(mode);
        expect(
          ButterflySettings.fromPrefs(prefs).cameraControlsVisibility,
          mode,
        );
        expect(
          ButterflySettings.fromJson(cubit.state.toJson())
              .cameraControlsVisibility,
          mode,
        );
        expect(prefs.containsKey('zoom_enabled'), isFalse);
      }
    });
  });

  test(
    'removing a connection clears only its template favorites and default',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      const defaultDirectory = '/default';
      const local = LocalStorage(name: 'Notes', paths: {'': '/notes'});
      SharedPreferences.setMockInitialValues({
        'connections': [local.toJson()],
        'default_remote': local.identifier,
        'document_path': defaultDirectory,
      });
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      const device = FavoriteLocation(remote: '', path: 'Math');
      await cubit.toggleFavoriteTemplate(device);
      await cubit.toggleFavoriteTemplate(
        device.copyWith(remote: local.identifier),
      );
      await cubit.deleteRemote(local.identifier);
      expect(cubit.state.favoriteTemplates, [device]);
      expect(cubit.state.connections, isEmpty);
      expect(cubit.state.defaultRemote, isEmpty);
      expect(cubit.state.documentPath, defaultDirectory);
      expect(ButterflySettings.fromPrefs(prefs).defaultRemote, isEmpty);
    },
  );

  test(
    'history preserves device paths and distinguishes storage-relative paths',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      const relative = AssetLocation(path: '/notes/note.bfly');
      final absolute = AssetLocation.local('/notes/note.bfly', true);
      await cubit.addRecentHistory(relative);
      await cubit.addRecentHistory(absolute);
      expect(ButterflySettings.fromPrefs(prefs).history, [absolute, relative]);
      expect(
        documentStatePathKey(absolute),
        isNot(documentStatePathKey(relative)),
      );
    },
  );

  test('uses the date placeholder as the default file name', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    expect(ButterflySettings.fromPrefs(prefs).defaultFileName, '{date}');
    expect(const ButterflySettings().defaultFileName, '{date}');
  });

  test('persists the default file name pattern', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(prefs);

    await cubit.changeDefaultFileName('  Notes {date}  ');

    expect(cubit.state.defaultFileName, 'Notes {date}');
    expect(prefs.getString('default_file_name'), 'Notes {date}');
    expect(ButterflySettings.fromPrefs(prefs).defaultFileName, 'Notes {date}');
  });

  test('an empty file name restores the default pattern', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(prefs);

    await cubit.changeDefaultFileName('Custom');
    await cubit.changeDefaultFileName('  ');

    expect(cubit.state.defaultFileName, kDefaultFileName);
    expect(prefs.getString('default_file_name'), kDefaultFileName);
  });

  test('normalizes an empty persisted file name to the default', () async {
    SharedPreferences.setMockInitialValues({'default_file_name': '  '});
    final prefs = await SharedPreferences.getInstance();

    expect(
      ButterflySettings.fromPrefs(prefs).defaultFileName,
      kDefaultFileName,
    );
  });

  test('enables document encryption for an existing connection', () async {
    const remote = DavRemoteStorage(
      name: 'Encrypted remote',
      username: 'user',
      url: 'https://example.com/dav',
    );
    SharedPreferences.setMockInitialValues({
      'connections': [remote.toJson()],
    });
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(prefs);
    addTearDown(cubit.close);

    await cubit.enableConnectionEncryption(remote.identifier);

    final updated = cubit.state.getRemote(remote.identifier);
    expect(updated?.isConnectionEncryptionEnabled, isTrue);
    final restored = ButterflySettings.fromPrefs(prefs)
        .getRemote(remote.identifier);
    expect(restored?.isConnectionEncryptionEnabled, isTrue);
  });

  test(
    'changing connection icons persists without changing credentials',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      const remote = DavRemoteStorage(
        name: 'Cloud',
        username: 'user',
        url: 'https://example.com/dav',
        paths: {'': 'Butterfly'},
      );
      const local = LocalStorage(name: 'Local', paths: {'': '/notes'});
      SharedPreferences.setMockInitialValues({
        'connections': [local.toJson(), remote.toJson()],
        'default_remote': remote.identifier,
      });
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      await passwordStorage.write(remote, 'saved-password');
      final original = cubit.state.connections;
      final icon = Uint8List.fromList([1, 2, 3]);

      for (final storage in original) {
        await cubit.changeConnectionIcon(storage.identifier, icon);
        expect(
          ButterflySettings.fromPrefs(prefs)
              .getRemote(storage.identifier)
              ?.icon,
          icon,
        );
        await cubit.changeConnectionIcon(storage.identifier, null);
      }
      expect(ButterflySettings.fromPrefs(prefs).connections, original);
      expect(cubit.state.defaultRemote, remote.identifier);
      expect(await passwordStorage.read(remote), 'saved-password');
    },
  );

  test('persists automatic backup settings', () async {
    const remote = DavRemoteStorage(
      name: 'Backup target',
      username: 'user',
      url: 'https://example.com/dav',
    );
    SharedPreferences.setMockInitialValues({
      'connections': [remote.toJson()],
    });
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(prefs);
    addTearDown(cubit.close);

    await cubit.changeBackupRemote(remote.identifier);
    await cubit.changeBackupInterval(const Duration(hours: 6));
    await cubit.changeAutomaticBackup(true);
    await cubit.updateLastBackup(DateTime.utc(2026, 8, 12, 14));

    final restored = ButterflySettings.fromPrefs(prefs);
    expect(restored.backupRemote, remote.identifier);
    expect(restored.backupIntervalMinutes, 360);
    expect(restored.automaticBackup, isTrue);
    expect(restored.lastBackup, DateTime.utc(2026, 8, 12, 14));
  });

  test('navigation sensitivities do not inherit old shared values', () async {
    SharedPreferences.setMockInitialValues({
      'gesture_sensitivity': 2.0,
      'scroll_sensitivity': 3.0,
    });
    final prefs = await SharedPreferences.getInstance();

    final settings = ButterflySettings.fromPrefs(prefs);
    expect(settings.panGestureSensitivity, 1);
    expect(settings.zoomGestureSensitivity, 1);
    expect(settings.rotationGestureSensitivity, 1);
    expect(settings.scrollPanSensitivity, 1);
  });

  test('persists independent navigation sensitivities', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(prefs);
    addTearDown(cubit.close);

    await cubit.changePanGestureSensitivity(2);
    await cubit.changeZoomGestureSensitivity(3);
    await cubit.changeRotationGestureSensitivity(4);
    await cubit.changeScrollPanSensitivity(5);

    final reloaded = ButterflySettings.fromPrefs(prefs);
    expect(reloaded.panGestureSensitivity, 2);
    expect(reloaded.zoomGestureSensitivity, 3);
    expect(reloaded.rotationGestureSensitivity, 4);
    expect(reloaded.scrollPanSensitivity, 5);
  });

  test('JSON navigation sensitivities use their own values', () {
    final settings = ButterflySettings.fromJson({
      'panGestureSensitivity': 2.0,
      'zoomGestureSensitivity': 3.0,
      'rotationGestureSensitivity': 4.0,
      'scrollPanSensitivity': 5.0,
    });

    expect(settings.panGestureSensitivity, 2);
    expect(settings.zoomGestureSensitivity, 3);
    expect(settings.rotationGestureSensitivity, 4);
    expect(settings.scrollPanSensitivity, 5);
  });

  test(
    'resetting selection tolerance leaves scroll sensitivity alone',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);

      await cubit.changeSelectSensitivity(3);
      await cubit.changeScrollPanSensitivity(2);
      await cubit.resetSelectSensitivity();

      expect(cubit.state.selectSensitivity, 1);
      expect(cubit.state.scrollPanSensitivity, 2);
    },
  );

  test('persists default document locks', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(prefs);
    addTearDown(cubit.close);
    const persistence = DocumentStatePersistenceSettings(
      defaultLocks: PersistentLockState(
        lockZoom: true,
        lockHorizontal: true,
        lockVertical: true,
      ),
    );

    await cubit.changeDocumentStatePersistence(persistence);

    final restored = ButterflySettings.fromPrefs(prefs);
    expect(
      restored.documentStatePersistence.defaultLocks,
      persistence.defaultLocks,
    );
  });

  test('persists the automatic thumbnail state setting', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(prefs);
    addTearDown(cubit.close);

    await cubit.changeDocumentStatePersistence(
      const DocumentStatePersistenceSettings(autoThumbnail: false),
    );

    expect(
      ButterflySettings.fromPrefs(prefs).documentStatePersistence.autoThumbnail,
      isFalse,
    );
  });

  group('SettingsCubit resets', () {
    test(
      'resets selected settings while preserving unrelated values',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final cubit = SettingsCubit(prefs);
        await cubit.changeTheme(ThemeMode.dark);
        await cubit.changeTouchSensitivity(2);

        await cubit.resetSettings(
          (current, defaults) =>
              current.copyWith(touchSensitivity: defaults.touchSensitivity),
        );

        expect(cubit.state.touchSensitivity, 1);
        expect(cubit.state.theme, ThemeMode.dark);
        expect(prefs.getDouble('touch_sensitivity'), 1);
        expect(prefs.getString('theme_mode'), ThemeMode.dark.name);
      },
    );

    test(
      'import ignores unavailable connections and foreign backup history',
      () async {
        SharedPreferences.setMockInitialValues({
          'connections': [const LocalStorage(name: 'Here').toJson()],
          'backup_remote': 'Here',
          'last_backup': '2026-01-01T00:00:00Z',
        });
        final prefs = await SharedPreferences.getInstance();
        final cubit = SettingsCubit(prefs);
        addTearDown(cubit.close);
        await cubit.importSettings(
          '{"backupRemote":"Here","lastBackup":"2027-01-01T00:00:00Z",'
          '"defaultRemote":"Away","backupIntervalMinutes":0,'
          '"favoriteTemplates":[{"path":"Math","remote":"Away"},{"path":"Core"}]}',
        );
        expect(cubit.state.lastBackup, DateTime.utc(2026));
        expect(cubit.state.defaultRemote, isEmpty);
        expect(cubit.state.favoriteTemplates, [
          const FavoriteLocation(path: 'Core'),
        ]);
        expect(cubit.state.backupIntervalMinutes, 60);
        await cubit.importSettings(
          '{"backupRemote":"Away","automaticBackup":true}',
        );
        final restored = ButterflySettings.fromPrefs(prefs);
        expect(restored.backupRemote, isEmpty);
        expect(restored.automaticBackup, isFalse);
        expect(restored.lastBackup, isNull);
      },
    );

    test('a legacy import keeps local documents accessible', () async {
      SharedPreferences.setMockInitialValues({'document_path': '/current'});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      await cubit.importSettings(
        '{"documentPath":"/old","touchSensitivity":2}',
      );
      expect(cubit.state.documentPath, '/current');
      expect(cubit.state.touchSensitivity, 2);
      expect(ButterflySettings.fromPrefs(prefs).documentPath, '/current');
    });

    test(
      'reset keeps the data folder and restores automatic pen detection',
      () async {
        SharedPreferences.setMockInitialValues({'document_path': '/current'});
        final prefs = await SharedPreferences.getInstance();
        final cubit = SettingsCubit(prefs);
        addTearDown(cubit.close);
        await cubit.changePenOnlyInput(true);
        await cubit.resetAllSettings();
        final restored = ButterflySettings.fromPrefs(prefs);
        expect(restored.documentPath, '/current');
        expect(restored.penOnlyInput, isNull);
      },
    );

    test('resets all settings but preserves recent history', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      const location = AssetLocation(path: '/note.bfly');
      await cubit.addRecentHistory(location);
      await cubit.changeTheme(ThemeMode.dark);
      await cubit.changeTouchSensitivity(2);

      await cubit.resetAllSettings();

      expect(cubit.state.theme, ThemeMode.system);
      expect(cubit.state.touchSensitivity, 1);
      expect(cubit.state.history, [location]);
      expect(prefs.getString('theme_mode'), ThemeMode.system.name);
      expect(prefs.getDouble('touch_sensitivity'), 1);
    });
  });

  group('SettingsCubit recent history', () {
    test(
      'deduplicates matching locations with and without leading slash',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final cubit = SettingsCubit(prefs);

        await cubit.addRecentHistory(const AssetLocation(path: 'note.bfly'));
        await cubit.addRecentHistory(const AssetLocation(path: '/note.bfly'));

        expect(cubit.state.history, [const AssetLocation(path: '/note.bfly')]);
      },
    );

    test('normalizes and deduplicates persisted recent history', () async {
      SharedPreferences.setMockInitialValues({
        'history': [
          const AssetLocation(path: 'note.bfly').toJson(),
          const AssetLocation(path: '/note.bfly').toJson(),
        ],
      });
      final prefs = await SharedPreferences.getInstance();

      final settings = ButterflySettings.fromPrefs(prefs);

      expect(settings.history, [const AssetLocation(path: '/note.bfly')]);
    });

    test(
      'deletion removes exact and nested references from the same storage only',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final cubit = SettingsCubit(prefs);
        addTearDown(cubit.close);
        const folder = AssetLocation(path: '/Alpha');
        const child = AssetLocation(path: '/Alpha/child.bfly');
        const sibling = AssetLocation(path: '/AlphaNote.bfly');
        const remote = AssetLocation(
          path: '/Alpha/child.bfly',
          remote: 'Other',
        );
        const absolute = AssetLocation(
          path: '/Alpha/child.bfly',
          absolute: true,
        );
        for (final entry in [child, sibling, remote, absolute]) {
          await cubit.addRecentHistory(entry);
        }
        for (final entry in [folder, child, sibling]) {
          await cubit.toggleStarred(entry);
        }
        await cubit.removeAssetReferences(const AssetLocation(path: 'Alpha'));
        final restored = ButterflySettings.fromPrefs(prefs);
        expect(restored.history, [absolute, remote, sibling]);
        expect(restored.starred, [sibling.path]);
      },
    );

    test(
      'stars and history follow transfers and only document pins change',
      () async {
        const local = LocalStorage(name: 'Local');
        const cloud = DavRemoteStorage(
          name: 'Cloud',
          username: 'test',
          url: 'https://example.com',
          pinnedPaths: {
            'documents': ['/new', '/elsewhere'],
            'packs': ['/new'],
          },
        );
        SharedPreferences.setMockInitialValues({
          'connections': [local.toJson(), cloud.toJson()],
        });
        final prefs = await SharedPreferences.getInstance();
        final cubit = SettingsCubit(prefs);
        addTearDown(cubit.close);
        const note = AssetLocation(remote: 'Local', path: '/note.bfly');
        const folder = AssetLocation(remote: 'Cloud', path: '/new');
        final renamed = note.copyWith(path: '/renamed.bfly');
        await cubit.addRecentHistory(note);
        await cubit.toggleStarred(note);
        await cubit.moveAssetReferences(note, renamed);
        expect(cubit.state.isStarred(renamed), isTrue);
        await cubit.moveAssetReferences(
          renamed,
          folder.copyWith(path: '/new/note.bfly'),
        );
        final moved = folder.copyWith(path: '/moved');
        await cubit.moveAssetReferences(folder, moved, directory: true);
        expect(cubit.state.isStarred(renamed), isFalse);
        final movedNote = moved.copyWith(path: '/moved/note.bfly');
        expect(cubit.state.history, [movedNote]);
        expect(cubit.state.isStarred(movedNote), isTrue);
        expect(
          (cubit.getRemote('Cloud') as RemoteStorage).pinnedPaths['documents'],
          ['/moved', '/elsewhere'],
        );
        await cubit.removeAssetReferences(moved);
        final restored = ButterflySettings.fromPrefs(
          prefs,
        ).getRemote('Cloud') as RemoteStorage;
        expect(restored.starred[''] ?? [], isEmpty);
        expect(restored.pinnedPaths, {
          'documents': ['/elsewhere'],
          'packs': ['/new'],
        });
      },
    );

    test('does not emit or save when no asset references move', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      var emitted = 0;
      final subscription = cubit.stream.listen((_) => emitted++);

      await cubit.moveAssetReferences(
        const AssetLocation(path: '/missing.bfly'),
        const AssetLocation(path: '/new.bfly'),
      );
      await Future<void>.delayed(Duration.zero);

      expect(emitted, 0);
      await subscription.cancel();
    });

    test(
      'updates nested recent and starred references when a folder moves',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final cubit = SettingsCubit(prefs);

        const oldLocation = AssetLocation(path: '/old/note.bfly');
        const newLocation = AssetLocation(path: '/new/note.bfly');
        await cubit.addRecentHistory(oldLocation);
        await cubit.toggleStarred(oldLocation);
        await cubit.moveAssetReferences(
          const AssetLocation(path: '/old'),
          const AssetLocation(path: '/new'),
          directory: true,
        );

        expect(cubit.state.history, [newLocation]);
        expect(cubit.state.isStarred(oldLocation), false);
        expect(cubit.state.isStarred(newLocation), true);
      },
    );
  });
}
