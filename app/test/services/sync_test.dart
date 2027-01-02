import 'dart:async';

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/services/sync.dart';
import 'package:connectivity_plus_platform_interface/connectivity_plus_platform_interface.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mocks.dart';

class _Documents extends Mock implements DocumentFileSystem {}

class _Remote extends Mock implements RemoteFileSystem {}

class _Context extends Fake implements BuildContext {}

class _Connectivity extends ConnectivityPlatform {
  @override
  final Stream<List<ConnectivityResult>> onConnectivityChanged;

  _Connectivity([this.onConnectivityChanged = const Stream.empty()]);
}

class _SyncFileSystem extends MockButterflyFileSystem {
  final DocumentFileSystem documents;

  _SyncFileSystem(this.documents, {required super.settingsCubit});

  @override
  DocumentFileSystem buildDocumentSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) => documents;
}

FullSyncResult _result([List<SyncResult> results = const []]) => FullSyncResult(
  results: results,
  startTime: DateTime.utc(2025),
  endTime: DateTime.utc(2025),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const remote = RemoteSyncState(
    storage: DavRemoteStorage(username: '', url: ''),
    isSyncing: true,
  );

  test('sync progress is indeterminate until file counts are known', () {
    final scanning = remote.copyWith(
      progress: const {.documents: SyncProgress(isRunning: true)},
    );
    final overview = SyncOverview.fromStates([scanning]);
    expect(overview.status, SyncStatus.syncing);
    expect(overview.progress, isNull);
  });

  test('sync progress counts files across running batches only', () {
    final syncing = remote.copyWith(
      progress: const {
        .documents: SyncProgress(
          isRunning: true,
          processedFiles: 2,
          totalFiles: 8,
        ),
        .templates: SyncProgress(
          isRunning: true,
          processedFiles: 1,
          totalFiles: 2,
        ),
        .packs: SyncProgress(processedFiles: 5, totalFiles: 5),
      },
    );
    expect(SyncOverview.fromStates([syncing]).progress, 0.3);
    final done = syncing.copyWith(isSyncing: false);
    expect(SyncOverview.fromStates([done]).progress, isNull);
    final failed = done.copyWith(lastError: 'offline');
    expect(SyncOverview.fromStates([failed, syncing]).status, SyncStatus.error);
  });

  group('remote synchronization', () {
    const first = DavRemoteStorage(
      name: 'One',
      username: 'test',
      url: 'https://one.invalid',
    );
    const second = DavRemoteStorage(
      name: 'Two',
      username: 'test',
      url: 'https://two.invalid',
    );
    const failure = SyncResult(
      path: '/failed.bfly',
      action: .uploaded,
      success: false,
      error: 'Upload failed',
    );
    late _Remote server;
    late SettingsCubit settings;
    late _SyncFileSystem fileSystem;
    DateTime? lastSynced() =>
        (settings.getRemote(first.identifier) as RemoteStorage).lastSynced;

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      settings = SettingsCubit(await SharedPreferences.getInstance());
      addTearDown(settings.close);
      await settings.resetSettings(
        (state, _) => state.copyWith(
          connections: [first, second],
          syncMode: SyncMode.manual,
        ),
      );
      final documents = _Documents();
      server = _Remote();
      when(() => documents.remoteSystem).thenReturn(server);
      when(() => server.progressStream).thenAnswer((_) => const Stream.empty());
      when(() => server.conflictStream).thenAnswer((_) => const Stream.empty());
      when(() => server.operationsStream)
          .thenAnswer((_) => const Stream.empty());
      when(() => server.getAllSyncFiles()).thenAnswer((_) async => []);
      fileSystem = _SyncFileSystem(documents, settingsCubit: settings);
      addTearDown(fileSystem.dispose);
    });

    test(
      'a failed file scan blocks success until a fresh scan succeeds',
      () async {
        when(() => server.getAllSyncFiles())
            .thenThrow(StateError('scan failed'));
        when(() => server.fullSync()).thenAnswer((_) async => _result());
        final sync = RemoteSync(fileSystem, first);
        addTearDown(sync.dispose);
        await sync.sync();
        expect(sync.status, SyncStatus.error);
        expect(sync.state.lastError, contains('scan failed'));
        expect(sync.state.summary(.documents).failed, isTrue);
        expect(sync.state.summary(.templates).failed, isFalse);
        expect(lastSynced(), isNull);
        when(() => server.getAllSyncFiles()).thenAnswer((_) async => []);
        await sync.refreshFiles();
        expect(sync.status, SyncStatus.synced);
        expect(sync.state.lastError, isNull);
      },
    );

    test(
      'an unreadable queue is reported until the next successful scan',
      () async {
        when(() => server.operationsStream)
            .thenAnswer((_) => Stream.error(StateError('bad queue')));
        final sync = RemoteSync(fileSystem, first);
        addTearDown(sync.dispose);
        await Future<void>.delayed(Duration.zero);
        expect(sync.state.lastError, contains('bad queue'));
        when(() => server.operationsStream)
            .thenAnswer((_) => Stream.value([SyncOperation(.delete, '/A')]));
        await sync.refreshFiles();
        expect(sync.state.lastError, isNull);
        expect(sync.state.totalPendingFiles, 1);
      },
    );

    test(
      'pending and failed moves remain visible without cached files',
      () async {
        final operations = StreamController<List<SyncOperation>>.broadcast(
          sync: true,
        );
        addTearDown(operations.close);
        when(() => server.operationsStream)
            .thenAnswer((_) => operations.stream);
        when(() => server.fullSync()).thenAnswer(
          (_) async => _result(const [
            SyncResult(path: '/A/B', action: .queued, success: false),
          ]),
        );
        final sync = RemoteSync(fileSystem, first);
        addTearDown(sync.dispose);
        operations.add([SyncOperation(.move, '/B', destination: '/A/B')]);
        await sync.sync();
        expect(lastSynced(), isNull);
        expect(sync.status, SyncStatus.pending);
        expect(sync.state.entries.single.path, '/A/B');
        expect(SyncOverview.fromStates([sync.state]).pendingFiles, 1);
        expect(
          SyncOverview.fromStates([sync.state, remote]).status,
          SyncStatus.syncing,
        );
        operations.add([
          SyncOperation(
            .move,
            '/B',
            destination: '/A/B',
            status: .failed,
            lastError: 'denied',
          ),
        ]);
        expect(sync.status, SyncStatus.error);
        expect(sync.state.lastError, contains('denied'));
        expect(
          sync.state.summary(.documents, path: '/A/B/note.bfly').failed,
          isTrue,
        );
        expect(sync.state.summary(.documents, path: '/other').failed, isFalse);
        operations.add([]);
        await sync.refreshFiles();
        expect(sync.state.totalPendingFiles, 0);
        expect(sync.status, SyncStatus.synced);
        expect(sync.state.lastError, isNull);
      },
    );

    test(
      'recreated file systems inherit the last connectivity before scanning',
      () async {
        final original = ConnectivityPlatform.instance;
        final changes = StreamController<List<ConnectivityResult>>.broadcast();
        addTearDown(changes.close);
        ConnectivityPlatform.instance = _Connectivity(changes.stream);
        addTearDown(() => ConnectivityPlatform.instance = original);
        final service = SyncService(_Context(), fileSystem);
        addTearDown(service.dispose);
        final previous = service.getSync(first.identifier)!;
        changes.add([ConnectivityResult.none]);
        await Future<void>.delayed(Duration.zero);
        expect(previous.state.online, isFalse);
        clearInteractions(server);
        await settings.addCache(first.identifier, '/A');
        await Future<void>.delayed(Duration.zero);
        final current = service.getSync(first.identifier)!;
        expect(current, isNot(same(previous)));
        expect(current.state.online, isFalse);
        verifyInOrder([
          () => server.setOnlineStatus(false),
          () => server.getAllSyncFiles(),
        ]);
        changes.add([ConnectivityResult.wifi]);
        await Future<void>.delayed(Duration.zero);
        expect(current.state.online, isTrue);
        clearInteractions(server);
        await settings.addCache(first.identifier, '/B');
        await Future<void>.delayed(Duration.zero);
        verifyInOrder([
          () => server.setOnlineStatus(true),
          () => server.getAllSyncFiles(),
        ]);
      },
    );

    test(
      'unpinning and clearing remove the corresponding cache data',
      () async {
        final original = ConnectivityPlatform.instance;
        ConnectivityPlatform.instance = _Connectivity();
        addTearDown(() => ConnectivityPlatform.instance = original);
        when(() => server.deleteCachedContent(any())).thenAnswer((_) async {});
        await settings.resetSettings(
          (state, _) => state.copyWith(
            connections: [
              first.copyWith.pinnedPaths.put('packs', ['/']),
              second,
            ],
          ),
        );
        await settings.addCache(first.identifier, '/A');
        await settings.addCache(first.identifier, '/B');
        final service = SyncService(_Context(), fileSystem);
        addTearDown(service.dispose);
        List<String> pins() =>
            (settings.getRemote(first.identifier) as RemoteStorage)
                .getPinnedPaths(variant: 'documents');
        await service.removeDocumentCache(first.identifier, '/A');
        expect(pins(), ['/B']);
        await service.removeDocumentCache(first.identifier);
        expect(pins(), isEmpty);
        final current = settings.getRemote(first.identifier) as RemoteStorage;
        expect(current.pinnedPaths['packs'], ['/']);
        verifyInOrder([
          () => server.deleteCachedContent('/A'),
          () => server.deleteCachedContent('/'),
        ]);
      },
    );

    test('a partial failure keeps the last successful sync time', () async {
      final sync = RemoteSync(fileSystem, first);
      addTearDown(sync.dispose);
      await settings.updateLastSynced(first.identifier);
      final previous = lastSynced();
      final partial = _result(const [
        SyncResult(path: '/ok.bfly', action: .uploaded, success: true),
        failure,
      ]);
      when(() => server.fullSync()).thenAnswer((_) async => partial);
      final result = await sync.sync();
      expect(result[SyncFileSystemType.documents], same(partial));
      await sync.refreshFiles();
      expect(sync.status, SyncStatus.error);
      expect(sync.state.lastError, contains('/failed.bfly'));
      expect(sync.state.lastError, contains('Upload failed'));
      expect(sync.state.lastError, isNot(contains('/ok.bfly')));
      expect(lastSynced(), previous);

      when(() => server.fullSync()).thenAnswer((_) async => _result());
      await sync.sync();
      expect(sync.status, SyncStatus.synced);
      expect(sync.state.lastError, isNull);
    });

    test('sync all survives connection replacement after success', () async {
      final original = ConnectivityPlatform.instance;
      ConnectivityPlatform.instance = _Connectivity();
      addTearDown(() => ConnectivityPlatform.instance = original);
      when(() => server.fullSync()).thenAnswer((_) async => _result());
      final service = SyncService(_Context(), fileSystem);
      addTearDown(service.dispose);
      await service.sync();
      verify(() => server.fullSync()).called(2);
      for (final storage
          in settings.state.connections.whereType<RemoteStorage>()) {
        expect(storage.lastSynced, isNotNull);
      }
    });

    for (final partial in [false, true]) {
      test(
        partial
            ? 'resolving a conflict preserves an unrelated transfer error'
            : 'conflicts stay pending until resolved and then refresh the list',
        () async {
          const path = '/a.bfly';
          final conflicts = StreamController<SyncConflict>.broadcast();
          final pending = <SyncConflict>[];
          addTearDown(conflicts.close);
          when(() => server.conflictStream).thenAnswer((_) => conflicts.stream);
          when(() => server.pendingConflicts)
              .thenAnswer((_) => pending.toList());
          when(() => server.fullSync()).thenAnswer((_) async {
            pending.add(const SyncConflict(path: path));
            conflicts.add(pending.single);
            return _result([if (partial) failure]);
          });
          var file = SyncFile(
            isDirectory: false,
            location: const AssetLocation(path: path),
            localLastModified: DateTime.utc(2025, 5),
            remoteLastModified: DateTime.utc(2025, 6),
            syncedLastModified: DateTime.utc(2025, 4),
          );
          when(() => server.getAllSyncFiles()).thenAnswer((_) async => [file]);
          final sync = RemoteSync(fileSystem, first);
          addTearDown(sync.dispose);
          await sync.sync();
          expect(lastSynced(), isNull);
          expect(sync.state.hasConflicts, isTrue);
          expect(sync.status, SyncStatus.error);
          when(() => server.resolveConflict(path, .keepLocal)).thenAnswer(
            (_) async =>
                const SyncResult(path: path, action: .uploaded, success: false),
          );
          await sync.resolveConflict(.documents, path, .keepLocal);
          expect(sync.state.hasConflicts, isTrue);
          expect(sync.state.totalPendingFiles, 1);

          when(() => server.resolveConflict(path, .keepRemote)).thenAnswer((
            _,
          ) async {
            file = file.copyWith(localLastModified: file.remoteLastModified);
            pending.clear();
            return const SyncResult(
              path: path,
              action: .downloaded,
              success: true,
            );
          });
          await sync.resolveConflict(.documents, path, .keepRemote);
          expect(sync.state.hasConflicts, isFalse);
          expect(sync.state.totalPendingFiles, 0);
          expect(sync.status, partial ? SyncStatus.error : SyncStatus.synced);
          if (partial) expect(sync.state.lastError, contains(failure.path));
        },
      );
    }
  });
}
