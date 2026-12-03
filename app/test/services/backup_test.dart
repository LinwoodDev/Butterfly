import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/services/backup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mocks.dart';

void main() {
  group('backup scheduling', () {
    test('is due after the configured interval', () {
      final lastBackup = DateTime.utc(2026, 8, 12, 8);

      expect(
        isBackupDue(
          lastBackup,
          DateTime.utc(2026, 8, 12, 13, 59),
          const Duration(hours: 6),
        ),
        isFalse,
      );
      expect(
        isBackupDue(
          lastBackup,
          DateTime.utc(2026, 8, 12, 14),
          const Duration(hours: 6),
        ),
        isTrue,
      );
      expect(
        isBackupDue(null, DateTime.utc(2026, 8, 12), const Duration(days: 7)),
        isTrue,
      );
    });
  });

  test('automatic backup runs for a local connection', () async {
    const storage = LocalStorage(
      name: 'Local backup target',
      paths: {'': '/backups'},
    );
    SharedPreferences.setMockInitialValues({
      'connections': [storage.toJson()],
      'backup_remote': storage.identifier,
      'automatic_backup': true,
    });
    final settingsCubit = SettingsCubit(await SharedPreferences.getInstance());
    addTearDown(settingsCubit.close);
    final fileSystem = MockButterflyFileSystem(settingsCubit: settingsCubit);
    final createdAt = DateTime(2026, 10, 18, 14);
    final completed = settingsCubit.stream.firstWhere(
      (settings) => settings.lastBackup != null,
    );
    final service = BackupService(fileSystem, now: () => createdAt);
    addTearDown(service.dispose);

    await completed.timeout(const Duration(seconds: 5));

    final backup = await fileSystem
        .buildBackupSystem(storage)
        .getAsset(backupFileName(createdAt), listLevel: noListLevel);
    expect(backup, isA<RawFileSystemFile>());
    expect(settingsCubit.state.lastBackup, createdAt.toUtc());
  });
}
