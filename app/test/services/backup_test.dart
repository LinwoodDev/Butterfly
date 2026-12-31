import 'dart:async';
import 'dart:typed_data';

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/services/backup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mocks.dart';

class _InterruptedSource extends MockFileSystem {
  @override
  Future<RawFileSystemEntity?> readAsset(
    String path, {
    bool readData = true,
    bool forceRemote = false,
  }) async {
    if (path == '/private') throw StateError('Cannot read /private');
    return RawFileSystemDirectory(
      const AssetLocation(path: '/'),
      assets: [RawFileSystemDirectory(const AssetLocation(path: '/private'))],
    );
  }
}

class _InterruptedDocuments extends DocumentFileSystem {
  _InterruptedDocuments()
    : super.raw(
        _InterruptedSource(),
        config: const MockFileSystemConfig(),
        onEncode: encodeNoteFile,
        onDecode: decodeNoteFile,
      );
}

class _Target extends MockFileSystem {
  final firstWrite = Completer<void>();
  int attempts = 0;

  @override
  Future<void> updateFile(
    String path,
    Uint8List data, {
    bool forceSync = false,
  }) async {
    attempts++;
    if (attempts == 1) await firstWrite.future;
    await super.updateFile(path, data, forceSync: forceSync);
  }
}

class _BackupFileSystem extends MockButterflyFileSystem {
  _BackupFileSystem(SettingsCubit settings, {this.source})
    : super(settingsCubit: settings);

  final _Target a = _Target(), b = _Target();
  final DocumentFileSystem? source;

  @override
  DocumentFileSystem buildDocumentSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) => source ?? super.buildDocumentSystem(storage, forceRecreate);

  @override
  DirectoryFileSystem buildBackupSystem(
    ExternalStorage storage, {
    bool forceRecreate = false,
  }) => storage.identifier == 'A' ? a : b;
}

Future<_BackupFileSystem> _setup({DocumentFileSystem? source}) async {
  const a = LocalStorage(name: 'A', paths: {'': '/a'});
  const b = LocalStorage(name: 'B', paths: {'': '/b'});
  SharedPreferences.setMockInitialValues({
    'connections': [a.toJson(), b.toJson()],
    'backup_remote': a.identifier,
    'automatic_backup': source == null,
  });
  final settings = SettingsCubit(await SharedPreferences.getInstance());
  addTearDown(settings.close);
  final system = _BackupFileSystem(settings, source: source);
  addTearDown(system.dispose);
  return system;
}

void main() {
  test('an unreadable folder aborts the backup before upload', () async {
    final system = await _setup(source: _InterruptedDocuments());
    final service = BackupService(system);
    addTearDown(service.dispose);
    await expectLater(
      service.backupNow(),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('/private'),
        ),
      ),
    );
    expect(system.a.attempts, 0);
    expect(system.settingsCubit.state.lastBackup, isNull);
    expect(service.isRunning, isFalse);
  });

  testWidgets('a new destination gets its own job and success timestamp', (
    tester,
  ) async {
    final system = await _setup();
    final settings = system.settingsCubit;
    var now = DateTime.utc(2026, 8, 12);
    final service = BackupService(system, now: () => now);
    try {
      await tester.pump();
      final first = service.backupNow();
      expect(system.a.attempts, 1);
      now = now.add(const Duration(minutes: 5));
      await settings.changeBackupRemote('B');
      await tester.pump();
      expect(system.b.attempts, 0);
      system.a.firstWrite.complete();
      await tester.pump();
      expect(await system.a.hasAsset(await first), isTrue);
      expect(system.b.attempts, 1);
      expect(settings.state.lastBackup, isNull);
      expect(service.isRunning, isTrue);
      system.b.firstWrite.complete();
      await tester.pump();
      expect(await system.b.hasAsset(backupFileName(now)), isTrue);
      expect(settings.state.lastBackup, now);
      expect(service.isRunning, isFalse);
    } finally {
      service.dispose();
    }
  });

  for (final enabled in [false, true]) {
    testWidgets(
      'retry after a failure with automatic backup enabled=$enabled',
      (tester) async {
        final system = await _setup();
        final service = BackupService(system);
        try {
          await tester.pump();
          expect(system.a.attempts, 1);
          if (!enabled) await system.settingsCubit.changeAutomaticBackup(false);
          system.a.firstWrite.completeError(StateError('Write failed'));
          await tester.pump();
          await tester.pump(const Duration(minutes: 59));
          expect(system.a.attempts, 1);
          expect(system.settingsCubit.state.lastBackup, isNull);
          await tester.pump(const Duration(minutes: 1));
          expect(system.a.attempts, enabled ? 2 : 1);
          expect(
            system.settingsCubit.state.lastBackup,
            enabled ? isNotNull : isNull,
          );
        } finally {
          service.dispose();
        }
      },
    );
  }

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
