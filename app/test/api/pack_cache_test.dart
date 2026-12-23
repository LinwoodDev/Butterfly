import 'dart:async';
import 'dart:io';

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/services/sync.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mocks.dart';

class _Context extends Mock implements BuildContext {}

class _MockRemoteFileSystem extends Mock implements RemoteFileSystem {}

class _MockDocumentSystem extends TypedDirectoryFileSystem<NoteFile> {
  _MockDocumentSystem({this.fakeRemote})
    : super.raw(
        MockFileSystem(),
        config: const MockFileSystemConfig(),
        onEncode: encodeNoteFile,
        onDecode: decodeNoteFile,
      );

  final RemoteFileSystem? fakeRemote;

  @override
  RemoteFileSystem? get remoteSystem => fakeRemote;
}

class _CountingPackSystem extends TypedKeyFileSystem<NoteData> {
  _CountingPackSystem({this.fakeRemote})
    : super.raw(
        MockKeyFileSystem(),
        config: const MockFileSystemConfig(),
        onEncode: encodeNoteData,
        onDecode: decodeNoteData,
      );

  final RemoteFileSystem? fakeRemote;
  int initializeCalls = 0;
  int getKeysCalls = 0;
  int getFileCalls = 0;

  Future<void> Function()? initializeOverride;
  Future<List<String>> Function()? getKeysOverride;
  Future<NoteData?> Function(String key)? getFileOverride;

  @override
  RemoteFileSystem? get remoteSystem => fakeRemote;

  @override
  Future<void> initialize({bool force = false}) {
    initializeCalls++;
    return initializeOverride?.call() ?? super.initialize(force: force);
  }

  @override
  Future<List<String>> getKeys() {
    getKeysCalls++;
    return getKeysOverride?.call() ?? super.getKeys();
  }

  @override
  Future<NoteData?> getFile(String key) {
    getFileCalls++;
    return getFileOverride?.call(key) ?? super.getFile(key);
  }
}

class _TestFileSystem extends ButterflyFileSystem {
  _TestFileSystem(SettingsCubit settings) : super(_Context(), settings);

  final _CountingPackSystem localSystem = _CountingPackSystem();
  final Map<String, _CountingPackSystem> remoteSystems = {};
  final Map<String, _MockDocumentSystem> documentSystems = {};
  int disabledBuildCalls = 0;

  _CountingPackSystem systemFor(ExternalStorage? storage) {
    if (storage == null) return localSystem;
    return remoteSystems.putIfAbsent(
      storage.identifier,
      () => _CountingPackSystem(),
    );
  }

  @override
  DocumentFileSystem buildDocumentSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) => documentSystems[storage?.identifier ?? ''] ?? _MockDocumentSystem();

  @override
  TemplateFileSystem buildTemplateSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) => buildMockTemplateFileSystem();

  @override
  DocumentStateFileSystem buildDocumentStateSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) => buildMockDocumentStateFileSystem();

  @override
  PackFileSystem buildDefaultPackSystem({bool forceRecreate = false}) =>
      buildPackSystem(settingsCubit.state.getDefaultRemote(), forceRecreate);

  @override
  PackFileSystem buildPackSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) {
    if (storage?.paths['packs'] == '') {
      disabledBuildCalls++;
      return PackFileSystem.disabled(const MockFileSystemConfig());
    }
    return systemFor(storage);
  }
}

NoteData _makePack(String name, {ColorPalette? palette, Tool? preset}) {
  var pack = DocumentDefaults.createPack().setMetadata(
    DocumentDefaults.createMetadata(type: NoteFileType.pack, name: name),
  );
  if (palette != null) {
    pack = pack.setPalette('primary', palette);
  }
  if (preset != null) {
    pack = pack.setToolPreset('custom-pen', preset);
  }
  return pack;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ButterflyFileSystem pack cache (unit)', () {
    late _TestFileSystem fileSystem;
    late StreamController<ButterflySettings> settingsChanges;
    late ButterflySettings settings;

    setUp(() {
      settings = const ButterflySettings();
      settingsChanges = StreamController.broadcast(sync: true);
      final cubit = MockSettingsCubit();
      when(() => cubit.state).thenAnswer((_) => settings);
      when(() => cubit.stream).thenAnswer((_) => settingsChanges.stream);
      fileSystem = _TestFileSystem(cubit);
      addTearDown(fileSystem.dispose);
      addTearDown(settingsChanges.close);
    });

    test(
      'getUserPacks caches stored packs and omits synthetic Core.bfly',
      () async {
        final system = fileSystem.localSystem;
        await system.createFile('custom.bfly', _makePack('Custom'));

        final first = await fileSystem.getUserPacks();
        final second = await fileSystem.getUserPacks();

        expect(first.map((f) => f.pathWithoutLeadingSlash), ['custom.bfly']);
        expect(second, same(first));
        expect(system.getKeysCalls, 1);
        expect(system.getFileCalls, 1);
        expect(
          () => first.add(
            FileSystemFile(
              const AssetLocation(path: '/extra.bfly'),
              data: _makePack('Extra'),
            ),
          ),
          throwsUnsupportedError,
        );
      },
    );

    test('getCoreAndUserPacks shares cached user packs and preserves core defaults', () async {
      final system = fileSystem.localSystem;
      final customPalette = ColorPalette(colors: [SRGBColor(0xFF112233)]);
      await system.createFile(
        kCorePackFileName,
        _makePack('Core Override', palette: customPalette),
      );
      await system.createFile('studio.bfly', _makePack('Studio'));

      final userPacks = await fileSystem.getUserPacks();
      expect(system.getKeysCalls, 1);
      expect(system.getFileCalls, 2);

      final combinedFirst = await fileSystem.getCoreAndUserPacks();
      final combinedSecond = await fileSystem.getCoreAndUserPacks();

      // Building combined packs reuses cached user packs with zero extra reads.
      expect(system.getKeysCalls, 1);
      expect(system.getFileCalls, 2);
      expect(combinedSecond, same(combinedFirst));
      expect(userPacks.length, 2);
      expect(combinedFirst.first.$1, kCorePackFileName);
      expect(combinedFirst.first.$2.getPalette('primary'), customPalette);
      // Core override still inherits bundled default presets from core pack.
      expect(combinedFirst.first.$2.getToolPreset('pen'), isNotNull);
      expect(combinedFirst.map((entry) => entry.$1), [
        kCorePackFileName,
        'studio.bfly',
      ]);
      expect(
        () => combinedFirst.add(('extra.bfly', _makePack('Extra'))),
        throwsUnsupportedError,
      );
    });

    test(
      'calling getCoreAndUserPacks first also warms getUserPacks cache',
      () async {
        final system = fileSystem.localSystem;
        await system.createFile('studio.bfly', _makePack('Studio'));

        final combined = await fileSystem.getCoreAndUserPacks();
        final userPacks = await fileSystem.getUserPacks();

        expect(system.getKeysCalls, 1);
        expect(system.getFileCalls, 1);
        expect(combined.map((e) => e.$1), [kCorePackFileName, 'studio.bfly']);
        expect(userPacks.map((f) => f.pathWithoutLeadingSlash), [
          'studio.bfly',
        ]);
      },
    );

    test(
      'deduplicates concurrent getUserPacks and getCoreAndUserPacks loads',
      () async {
        final system = fileSystem.localSystem;
        await system.createFile('studio.bfly', _makePack('Studio'));
        final gate = Completer<List<String>>();
        system.getKeysOverride = () => gate.future;

        final userFuture1 = fileSystem.getUserPacks();
        final userFuture2 = fileSystem.getUserPacks();
        final combinedFuture1 = fileSystem.getCoreAndUserPacks();
        final combinedFuture2 = fileSystem.getCoreAndUserPacks();
        expect(combinedFuture2, same(combinedFuture1));

        gate.complete(['/studio.bfly']);

        final results = await Future.wait([
          userFuture1,
          userFuture2,
          combinedFuture1,
          combinedFuture2,
        ]);
        expect(system.getKeysCalls, 1);
        expect(system.getFileCalls, 1);
        expect(results[1], same(results[0]));
        expect(results[3], same(results[2]));
      },
    );

    test('invalidatePackStorage only evicts the targeted storage', () async {
      const remote = LocalStorage(name: 'Work', paths: {'': '/work'});
      final local = fileSystem.localSystem;
      final remoteSystem = fileSystem.systemFor(remote);
      await local.createFile('local.bfly', _makePack('Local'));
      await remoteSystem.createFile('remote.bfly', _makePack('Remote'));

      await fileSystem.getCoreAndUserPacks();
      await fileSystem.getCoreAndUserPacks(remote);
      expect(local.getKeysCalls, 1);
      expect(remoteSystem.getKeysCalls, 1);

      fileSystem.invalidatePackStorage(remote);

      await fileSystem.getCoreAndUserPacks();
      await fileSystem.getCoreAndUserPacks(remote);
      expect(local.getKeysCalls, 1);
      expect(remoteSystem.getKeysCalls, 2);

      fileSystem.invalidatePackStorage(null);

      await fileSystem.getCoreAndUserPacks();
      await fileSystem.getCoreAndUserPacks(remote);
      expect(local.getKeysCalls, 2);
      expect(remoteSystem.getKeysCalls, 2);
    });

    test('createPack, updatePack, removeCachedPackSystem, and invalidatePacks clear cache', () async {
      final system = fileSystem.localSystem;
      expect(await fileSystem.getUserPacks(), isEmpty);
      expect(system.getKeysCalls, 1);

      await fileSystem.createPack(_makePack('First'), name: 'first');
      final afterCreate = await fileSystem.getUserPacks();
      expect(afterCreate.map((f) => f.pathWithoutLeadingSlash), ['first.bfly']);
      // createPack itself populated the cache via getUserPacks.
      expect(system.getKeysCalls, 2);

      final updated = _makePack('First Updated');
      await fileSystem.updatePack(
        const PackAssetLocation('first.bfly', 'preset'),
        updated,
      );
      final afterUpdate = await fileSystem.getUserPacks();
      expect(afterUpdate.single.data!.name, 'First Updated');
      expect(system.getKeysCalls, 3);

      fileSystem.removeCachedPackSystem(null);
      await fileSystem.getUserPacks();
      expect(system.getKeysCalls, 4);

      fileSystem.invalidatePacks();
      await fileSystem.getUserPacks();
      expect(system.getKeysCalls, 5);
    });

    test('settings changes invalidate only affected storages and keep packs warm on input changes', () async {
      const remoteA = LocalStorage(name: 'RemoteA', paths: {'': '/a'});
      const remoteB = LocalStorage(name: 'RemoteB', paths: {'': '/b'});
      settings = settings.copyWith(connections: [remoteA, remoteB]);
      settingsChanges.add(settings);

      final local = fileSystem.localSystem;
      final systemA = fileSystem.systemFor(remoteA);
      final systemB = fileSystem.systemFor(remoteB);
      await local.createFile('local.bfly', _makePack('Local'));
      await systemA.createFile('a.bfly', _makePack('A'));
      await systemB.createFile('b.bfly', _makePack('B'));

      await fileSystem.getCoreAndUserPacks();
      await fileSystem.getCoreAndUserPacks(remoteA);
      await fileSystem.getCoreAndUserPacks(remoteB);
      expect(local.getKeysCalls, 1);
      expect(systemA.getKeysCalls, 1);
      expect(systemB.getKeysCalls, 1);

      // Changing inputConfiguration must NOT evict decoded pack archives.
      settings = settings.copyWith(
        inputConfiguration: const InputConfiguration(
          invertedPen: InputMapping(1),
        ),
      );
      settingsChanges.add(settings);
      await fileSystem.getCoreAndUserPacks();
      await fileSystem.getCoreAndUserPacks(remoteA);
      await fileSystem.getCoreAndUserPacks(remoteB);
      expect(local.getKeysCalls, 1);
      expect(systemA.getKeysCalls, 1);
      expect(systemB.getKeysCalls, 1);

      // Changing defaultRemote invalidates tool presets without evicting packs.
      await fileSystem.getToolPreset(InputMappingDefault.eraserPreset);
      expect(
        fileSystem.getToolPreset(InputMappingDefault.eraserPreset),
        isA<EraserTool>(),
      );
      settings = settings.copyWith(defaultRemote: remoteA.identifier);
      settingsChanges.add(settings);
      settings = settings.copyWith(defaultRemote: '');
      settingsChanges.add(settings);
      final reloadedPreset = fileSystem.getToolPreset(
        InputMappingDefault.eraserPreset,
      );
      expect(reloadedPreset, isA<Future<Tool?>>());
      await reloadedPreset;
      await fileSystem.getCoreAndUserPacks();
      await fileSystem.getCoreAndUserPacks(remoteA);
      await fileSystem.getCoreAndUserPacks(remoteB);
      expect(local.getKeysCalls, 1);
      expect(systemA.getKeysCalls, 1);
      expect(systemB.getKeysCalls, 1);

      // Modifying remoteA invalidates ONLY remoteA.
      final modifiedA = remoteA.copyWith(paths: {'': '/a-v2'});
      settings = settings.copyWith(connections: [modifiedA, remoteB]);
      settingsChanges.add(settings);
      await fileSystem.getCoreAndUserPacks();
      await fileSystem.getCoreAndUserPacks(modifiedA);
      await fileSystem.getCoreAndUserPacks(remoteB);
      expect(local.getKeysCalls, 1);
      expect(systemA.getKeysCalls, 2);
      expect(systemB.getKeysCalls, 1);

      // Changing documentPath invalidates ONLY local storage.
      settings = settings.copyWith(documentPath: '/new-local-docs');
      settingsChanges.add(settings);
      await fileSystem.getCoreAndUserPacks();
      await fileSystem.getCoreAndUserPacks(modifiedA);
      await fileSystem.getCoreAndUserPacks(remoteB);
      expect(local.getKeysCalls, 2);
      expect(systemA.getKeysCalls, 2);
      expect(systemB.getKeysCalls, 1);

      // Removing remoteB invalidates ONLY remoteB.
      settings = settings.copyWith(connections: [modifiedA]);
      settingsChanges.add(settings);
      await fileSystem.getCoreAndUserPacks();
      await fileSystem.getCoreAndUserPacks(modifiedA);
      await fileSystem.getCoreAndUserPacks(remoteB);
      expect(local.getKeysCalls, 2);
      expect(systemA.getKeysCalls, 2);
      expect(systemB.getKeysCalls, 2);
    });

    test('invalidating a pending load prevents stale results from polluting caches', () async {
      final system = fileSystem.localSystem;
      await system.createFile('fresh.bfly', _makePack('Fresh'));
      final staleKeys = Completer<List<String>>();
      system.getKeysOverride = () => staleKeys.future;

      final oldCombined = fileSystem.getCoreAndUserPacks();
      await Future<void>.delayed(Duration.zero);

      fileSystem.invalidatePackStorage(null);
      system.getKeysOverride = null;

      final freshCombined = await fileSystem.getCoreAndUserPacks();
      expect(freshCombined.map((e) => e.$1), [kCorePackFileName, 'fresh.bfly']);

      // Now complete the stale in-flight load with an empty key list.
      staleKeys.complete(const []);
      expect((await oldCombined).map((e) => e.$1), [kCorePackFileName]);

      // Both caches must still hold the fresh result, not the stale one.
      expect((await fileSystem.getCoreAndUserPacks()).map((e) => e.$1), [
        kCorePackFileName,
        'fresh.bfly',
      ]);
      expect(
        (await fileSystem.getUserPacks()).map((f) => f.pathWithoutLeadingSlash),
        ['fresh.bfly'],
      );
      expect(system.getKeysCalls, 2);
    });

    test('transient per-file decode error returns valid packs without caching incomplete result', () async {
      final system = fileSystem.localSystem;
      await system.createFile('good.bfly', _makePack('Good'));
      await system.createFile('flaky.bfly', _makePack('Flaky'));

      var failFlaky = true;
      system.getFileOverride = (key) {
        if (failFlaky && key.endsWith('flaky.bfly')) {
          return Future.error(
            const FormatException('Invalid document encryption password'),
          );
        }
        return system.fileSystem
            .getFile(key)
            .then((bytes) => bytes == null ? null : decodeNoteData(bytes));
      };

      final partialUser = await fileSystem.getUserPacks();
      expect(partialUser.map((f) => f.pathWithoutLeadingSlash), ['good.bfly']);
      final partialCombined = await fileSystem.getCoreAndUserPacks();
      expect(partialCombined.map((e) => e.$1), [
        kCorePackFileName,
        'good.bfly',
      ]);
      // Neither call cached the incomplete snapshot, so both queried storage.
      expect(system.getKeysCalls, 2);

      // Once the transient decode error clears, the next read reloads and caches.
      failFlaky = false;
      final fullCombined = await fileSystem.getCoreAndUserPacks();
      expect(fullCombined.map((e) => e.$1), [
        kCorePackFileName,
        'good.bfly',
        'flaky.bfly',
      ]);
      expect(system.getKeysCalls, 3);

      // Subsequent reads are now cached.
      final cachedUser = await fileSystem.getUserPacks();
      expect(cachedUser.map((f) => f.pathWithoutLeadingSlash), [
        'good.bfly',
        'flaky.bfly',
      ]);
      expect(system.getKeysCalls, 3);
    });

    test('null file read for a listed key is not cached permanently', () async {
      final system = fileSystem.localSystem;
      await system.createFile('good.bfly', _makePack('Good'));
      await system.createFile('vanished.bfly', _makePack('Vanished'));

      var returnNull = true;
      system.getFileOverride = (key) {
        if (returnNull && key.endsWith('vanished.bfly')) {
          return Future.value(null);
        }
        return system.fileSystem
            .getFile(key)
            .then((bytes) => bytes == null ? null : decodeNoteData(bytes));
      };

      final partial = await fileSystem.getUserPacks();
      expect(partial.map((f) => f.pathWithoutLeadingSlash), ['good.bfly']);
      expect(system.getKeysCalls, 1);

      returnNull = false;
      final full = await fileSystem.getUserPacks();
      expect(full.map((f) => f.pathWithoutLeadingSlash), [
        'good.bfly',
        'vanished.bfly',
      ]);
      expect(system.getKeysCalls, 2);

      // Complete result is now cached.
      await fileSystem.getUserPacks();
      expect(system.getKeysCalls, 2);
    });

    test('getKeys and initialize errors are evicted and retried', () async {
      final system = fileSystem.localSystem;
      await system.createFile('studio.bfly', _makePack('Studio'));

      system.initializeOverride = () => Future.error(StateError('init boom'));
      await expectLater(fileSystem.getUserPacks(), throwsStateError);
      // NetworkException on local storage (remoteSystem == null) must rethrow.
      system.initializeOverride = () => Future.error(
        const NetworkException(
          'Local error',
          type: NetworkErrorType.connection,
        ),
      );
      await expectLater(
        fileSystem.getUserPacks(),
        throwsA(isA<NetworkException>()),
      );
      system.initializeOverride = null;

      system.getKeysOverride = () => Future.error(StateError('list boom'));
      await expectLater(fileSystem.getCoreAndUserPacks(), throwsStateError);
      system.getKeysOverride = null;

      final loaded = await fileSystem.getCoreAndUserPacks();
      expect(loaded.map((e) => e.$1), [kCorePackFileName, 'studio.bfly']);
      expect(system.getKeysCalls, 2);
      await fileSystem.getCoreAndUserPacks();
      expect(system.getKeysCalls, 2);
    });

    test('offline remote initialize fallback returns cached packs without pinning cache', () async {
      const remote = LocalStorage(name: 'Cloud', paths: {'': '/cloud'});
      final fakeRemote = _MockRemoteFileSystem();
      var offline = true;
      when(() => fakeRemote.isOnline).thenAnswer((_) => !offline);
      final remoteSystem = _CountingPackSystem(fakeRemote: fakeRemote);
      fileSystem.remoteSystems[remote.identifier] = remoteSystem;
      await remoteSystem.createFile('cloud.bfly', _makePack('Cloud Pack'));

      remoteSystem.initializeOverride = () async {
        if (offline) {
          throw const NetworkException(
            'Offline',
            type: NetworkErrorType.connection,
          );
        }
      };

      final offlinePacks = await fileSystem.getUserPacks(remote);
      expect(offlinePacks.map((f) => f.pathWithoutLeadingSlash), [
        'cloud.bfly',
      ]);
      expect(remoteSystem.initializeCalls, 1);

      // Offline fallback must NOT be permanently cached.
      offline = false;
      final onlinePacks = await fileSystem.getUserPacks(remote);
      expect(onlinePacks.map((f) => f.pathWithoutLeadingSlash), ['cloud.bfly']);
      expect(remoteSystem.initializeCalls, 2);

      // Now that online initialize succeeded cleanly, cache hits.
      await fileSystem.getUserPacks(remote);
      expect(remoteSystem.initializeCalls, 2);
    });

    test('remote getKeys offline fallback is not cached even when initialize succeeds', () async {
      const remote = LocalStorage(name: 'Cloud', paths: {'': '/cloud'});
      final fakeRemote = _MockRemoteFileSystem();
      var online = true;
      when(() => fakeRemote.isOnline).thenAnswer((_) => online);
      final remoteSystem = _CountingPackSystem(fakeRemote: fakeRemote);
      fileSystem.remoteSystems[remote.identifier] = remoteSystem;
      await remoteSystem.createFile('cached.bfly', _makePack('Cached Pack'));

      // Simulate initialize() succeeding, then getKeys() falling back offline
      // (setting remoteSystem.isOnline = false without throwing).
      var simulateTransientOffline = true;
      remoteSystem.getKeysOverride = () async {
        if (simulateTransientOffline) {
          online = false;
        }
        return remoteSystem.fileSystem.getKeys();
      };

      final partialUser = await fileSystem.getUserPacks(remote);
      expect(partialUser.map((f) => f.pathWithoutLeadingSlash), [
        'cached.bfly',
      ]);
      final partialCombined = await fileSystem.getCoreAndUserPacks(remote);
      expect(partialCombined.map((e) => e.$1), [
        kCorePackFileName,
        'cached.bfly',
      ]);
      // Neither call cached the offline fallback snapshot.
      expect(remoteSystem.getKeysCalls, 2);

      // Once back online with a new remote pack available, next load reloads and caches.
      simulateTransientOffline = false;
      online = true;
      await remoteSystem.createFile(
        'remote_only.bfly',
        _makePack('Remote Only'),
      );

      final fullUser = await fileSystem.getUserPacks(remote);
      expect(fullUser.map((f) => f.pathWithoutLeadingSlash).toSet(), {
        'cached.bfly',
        'remote_only.bfly',
      });
      expect(remoteSystem.getKeysCalls, 3);

      // Complete online snapshot is now cached.
      await fileSystem.getUserPacks(remote);
      expect(remoteSystem.getKeysCalls, 3);
    });

    test('getToolPreset stays single-pack on cold cache and reuses warm pack cache', () async {
      final system = fileSystem.localSystem;
      final customPen = PenTool();
      await system.createFile(
        'custom.bfly',
        _makePack('Studio', preset: customPen),
      );
      await system.createFile('other.bfly', _makePack('Other'));

      // Cold cache: single-pack lookup only, never enumerates all keys.
      const location = PackAssetLocation('custom.bfly', 'custom-pen');
      final coldTool = await fileSystem.getToolPreset(location);
      expect(coldTool, isA<PenTool>());
      expect(system.getKeysCalls, 0);
      expect(system.getFileCalls, 1);

      // Warm user pack cache, then clear only tool preset cache.
      await fileSystem.getUserPacks();
      expect(system.getKeysCalls, 1);
      final fileReadsBeforePreset = system.getFileCalls;
      fileSystem.invalidateToolPresets();

      // Resolving tool presets (with or without leading slash, or missing)
      // must reuse the warm pack cache with zero extra disk reads.
      expect(await fileSystem.getToolPreset(location), isA<PenTool>());
      expect(
        await fileSystem.getToolPreset(
          const PackAssetLocation('/custom.bfly', 'custom-pen'),
        ),
        isA<PenTool>(),
      );
      expect(
        await fileSystem.getToolPreset(
          const PackAssetLocation('missing.bfly', 'custom-pen'),
        ),
        isNull,
      );
      expect(system.getFileCalls, fileReadsBeforePreset);
    });

    test('disabled pack storage skips caching and returns empty / core-only safely', () async {
      const disabled = LocalStorage(
        name: 'Disabled',
        paths: {'': '/disabled', 'packs': ''},
      );
      settings = settings.copyWith(
        connections: [disabled],
        defaultRemote: disabled.identifier,
      );
      settingsChanges.add(settings);

      expect(await fileSystem.getUserPacks(disabled), isEmpty);
      expect(await fileSystem.getUserPacks(disabled), isEmpty);
      final combined = await fileSystem.getCoreAndUserPacks(disabled);
      expect(combined.map((e) => e.$1), [kCorePackFileName]);
      expect(
        await fileSystem.getToolPreset(InputMappingDefault.eraserPreset),
        isA<EraserTool>(),
      );
      expect(
        await fileSystem.getToolPreset(
          const PackAssetLocation('custom.bfly', 'pen'),
        ),
        isNull,
      );
      expect(
        fileSystem.getToolPresetPackName(
          const PackAssetLocation('custom.bfly', 'pen'),
        ),
        'custom',
      );
      // None of the disabled reads may build or cache a PackFileSystem entry.
      expect(fileSystem.disabledBuildCalls, 0);
      expect(fileSystem.debugPackCacheEntryCount, 0);
    });

    test('RemoteSync invalidates only the synced storage on pack sync and conflict resolution', () async {
      const remote = LocalStorage(name: 'Cloud', paths: {'': '/cloud'});
      final packRemote = _MockRemoteFileSystem();
      final docRemote = _MockRemoteFileSystem();
      when(() => packRemote.isOnline).thenReturn(true);
      when(() => packRemote.progressStream)
          .thenAnswer((_) => const Stream.empty());
      when(() => packRemote.conflictStream)
          .thenAnswer((_) => const Stream.empty());
      when(() => packRemote.getAllSyncFiles()).thenAnswer((_) async => []);
      when(() => docRemote.progressStream)
          .thenAnswer((_) => const Stream.empty());
      when(() => docRemote.conflictStream)
          .thenAnswer((_) => const Stream.empty());
      when(() => docRemote.getAllSyncFiles()).thenAnswer((_) async => []);

      final now = DateTime.utc(2026, 12, 23);
      when(
        () => docRemote.fullSync(conflictResolution: ConflictResolution.skip),
      ).thenAnswer(
        (_) async =>
            FullSyncResult(results: const [], startTime: now, endTime: now),
      );
      when(
        () => packRemote.fullSync(conflictResolution: ConflictResolution.skip),
      ).thenAnswer(
        (_) async =>
            FullSyncResult(results: const [], startTime: now, endTime: now),
      );
      when(
        () => packRemote.resolveConflict(
          '/cloud.bfly',
          ConflictResolution.keepRemote,
        ),
      ).thenAnswer(
        (_) async => const SyncResult(
          path: '/cloud.bfly',
          action: SyncAction.downloaded,
          success: true,
        ),
      );

      final remotePackSystem = _CountingPackSystem(fakeRemote: packRemote);
      fileSystem.remoteSystems[remote.identifier] = remotePackSystem;
      fileSystem.documentSystems[remote.identifier] = _MockDocumentSystem(
        fakeRemote: docRemote,
      );
      await fileSystem.localSystem.createFile('local.bfly', _makePack('Local'));
      await remotePackSystem.createFile('cloud.bfly', _makePack('Cloud'));

      final remoteSync = RemoteSync(fileSystem, remote);
      addTearDown(remoteSync.dispose);

      await fileSystem.getUserPacks();
      await fileSystem.getUserPacks(remote);
      expect(fileSystem.localSystem.getKeysCalls, 1);
      expect(remotePackSystem.getKeysCalls, 1);

      // Syncing documents must NOT invalidate pack caches.
      await remoteSync.syncFileSystem(SyncFileSystemType.documents);
      await fileSystem.getUserPacks();
      await fileSystem.getUserPacks(remote);
      expect(fileSystem.localSystem.getKeysCalls, 1);
      expect(remotePackSystem.getKeysCalls, 1);

      // Syncing packs invalidates ONLY the synced remote's pack cache.
      await remoteSync.syncFileSystem(SyncFileSystemType.packs);
      await fileSystem.getUserPacks();
      await fileSystem.getUserPacks(remote);
      expect(fileSystem.localSystem.getKeysCalls, 1);
      expect(remotePackSystem.getKeysCalls, 2);

      // Even a throwing pack sync invalidates via finally.
      when(
        () => packRemote.fullSync(conflictResolution: ConflictResolution.skip),
      ).thenThrow(StateError('partial sync failure'));
      await expectLater(
        remoteSync.syncFileSystem(SyncFileSystemType.packs),
        throwsStateError,
      );
      await fileSystem.getUserPacks();
      await fileSystem.getUserPacks(remote);
      expect(fileSystem.localSystem.getKeysCalls, 1);
      expect(remotePackSystem.getKeysCalls, 3);

      // Resolving a pack conflict invalidates ONLY that remote's pack cache.
      await remoteSync.resolveConflict(
        SyncFileSystemType.packs,
        '/cloud.bfly',
        ConflictResolution.keepRemote,
      );
      await fileSystem.getUserPacks();
      await fileSystem.getUserPacks(remote);
      expect(fileSystem.localSystem.getKeysCalls, 1);
      expect(remotePackSystem.getKeysCalls, 4);
    });
  });

  group('ButterflyFileSystem centralized invalidation (real storage)', () {
    late Directory tempDir;
    late SettingsCubit settings;
    late ButterflyFileSystem fileSystem;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('butterfly_pack_cache_');
      addTearDown(() => tempDir.delete(recursive: true));
      SharedPreferences.setMockInitialValues({
        'document_path': '${tempDir.path}/local',
      });
      settings = SettingsCubit(await SharedPreferences.getInstance());
      addTearDown(settings.close);
      fileSystem = ButterflyFileSystem(_Context(), settings);
      addTearDown(fileSystem.dispose);
    });

    test(
      'direct PackFileSystem writes automatically invalidate only that storage',
      () async {
        final secondary = LocalStorage(
          name: 'Secondary',
          paths: {'': '${tempDir.path}/secondary'},
        );
        final localPackSystem = fileSystem.buildPackSystem();
        final secondaryPackSystem = fileSystem.buildPackSystem(secondary);
        await localPackSystem.initialize();
        await secondaryPackSystem.initialize();

        // Populate both caches.
        expect(await fileSystem.getUserPacks(), isEmpty);
        await secondaryPackSystem.createFile('sec.bfly', _makePack('Sec'));
        final secondaryInitial = await fileSystem.getUserPacks(secondary);
        expect(secondaryInitial.map((f) => f.pathWithoutLeadingSlash), [
          'sec.bfly',
        ]);

        // createFile on local auto-invalidates local, NOT secondary.
        await localPackSystem.createFile('a.bfly', _makePack('Pack A'));
        final afterCreate = await fileSystem.getUserPacks();
        expect(afterCreate.map((f) => f.pathWithoutLeadingSlash), ['a.bfly']);
        expect(
          await fileSystem.getUserPacks(secondary),
          same(secondaryInitial),
        );

        // createFileWithName auto-invalidates.
        await localPackSystem.createFileWithName(
          _makePack('Pack B'),
          name: 'b',
          suffix: '.bfly',
        );
        final afterCreateWithName = await fileSystem.getUserPacks();
        expect(
          afterCreateWithName.map((f) => f.pathWithoutLeadingSlash).toSet(),
          {'a.bfly', 'b.bfly'},
        );

        // updateFile auto-invalidates both user packs and tool presets.
        await fileSystem.getToolPreset(
          const PackAssetLocation('a.bfly', 'custom-pen'),
        );
        await localPackSystem.updateFile(
          'a.bfly',
          _makePack('Pack A v2', preset: HandTool()),
        );
        final afterUpdate = await fileSystem.getUserPacks();
        expect(
          afterUpdate
              .firstWhere((f) => f.pathWithoutLeadingSlash == 'a.bfly')
              .data!
              .name,
          'Pack A v2',
        );
        expect(
          await fileSystem.getToolPreset(
            const PackAssetLocation('a.bfly', 'custom-pen'),
          ),
          isA<HandTool>(),
        );

        // renameFile auto-invalidates.
        await localPackSystem.renameFile('b.bfly', 'b_renamed.bfly');
        final afterRename = await fileSystem.getUserPacks();
        expect(afterRename.map((f) => f.pathWithoutLeadingSlash).toSet(), {
          'a.bfly',
          'b_renamed.bfly',
        });

        // deleteFile auto-invalidates.
        await localPackSystem.deleteFile('a.bfly');
        final afterDelete = await fileSystem.getUserPacks();
        expect(afterDelete.map((f) => f.pathWithoutLeadingSlash), [
          'b_renamed.bfly',
        ]);

        // reset auto-invalidates.
        await localPackSystem.reset();
        expect(await fileSystem.getUserPacks(), isEmpty);

        // Secondary cache stayed intact across all local mutations!
        expect(
          await fileSystem.getUserPacks(secondary),
          same(secondaryInitial),
        );
      },
    );

    test('forceRecreate evicts the replaced PackFileSystem cache entry', () async {
      final initialSystem = fileSystem.buildPackSystem();
      await initialSystem.initialize();
      await initialSystem.createFile('a.bfly', _makePack('Initial'));
      final cached = await fileSystem.getUserPacks();
      expect(cached.length, 1);
      expect(fileSystem.debugPackCacheEntryCount, 1);

      // Write a second pack externally on disk, then forceRecreate.
      final externalBytes = encodeNoteData(_makePack('External'));
      await File('${tempDir.path}/local/Packs/ext.bfly')
          .writeAsBytes(externalBytes);

      // Before forceRecreate or invalidation, cache still returns initial list.
      expect((await fileSystem.getUserPacks()).length, 1);

      fileSystem.buildPackSystem(null, true);
      expect(fileSystem.debugPackCacheEntryCount, 0);
      final reloaded = await fileSystem.getUserPacks();
      expect(fileSystem.debugPackCacheEntryCount, 1);
      expect(reloaded.map((f) => f.pathWithoutLeadingSlash).toSet(), {
        'a.bfly',
        'ext.bfly',
      });
    });

    test('modifying a connection in SettingsCubit evicts cached file systems and reloads from new path', () async {
      final storageV1 = LocalStorage(
        name: 'Studio',
        paths: {'': '${tempDir.path}/studio', 'packs': 'PacksV1'},
      );
      final storageV2 = storageV1.copyWith(
        paths: {'': '${tempDir.path}/studio', 'packs': 'PacksV2'},
      );
      expect(storageV2.identifier, storageV1.identifier);

      await settings.addRemote(storageV1, password: '');

      final oldDocSystem = fileSystem.buildDocumentSystem(storageV1);
      final oldPackSystem = fileSystem.buildPackSystem(storageV1);
      await oldPackSystem.initialize();
      await oldPackSystem.createFile('v1.bfly', _makePack('V1'));

      final v2Dir = Directory('${tempDir.path}/studio/PacksV2');
      await v2Dir.create(recursive: true);
      await File('${v2Dir.path}/v2.bfly')
          .writeAsBytes(encodeNoteData(_makePack('V2')));

      // Warm both local and Studio pack caches.
      final localPackSystem = fileSystem.buildPackSystem();
      await localPackSystem.initialize();
      await localPackSystem.createFile('local.bfly', _makePack('Local'));
      final localCached = await fileSystem.getUserPacks();
      final v1Cached = await fileSystem.getUserPacks(storageV1);
      expect(v1Cached.map((f) => f.pathWithoutLeadingSlash), ['v1.bfly']);

      // Modify Studio's packs path via SettingsCubit.
      await settings.addRemote(storageV2, password: '');
      await Future<void>.delayed(Duration.zero);

      // Both document and pack file systems for Studio must be recreated.
      expect(
        fileSystem.buildDocumentSystem(storageV2),
        isNot(same(oldDocSystem)),
      );
      expect(fileSystem.buildPackSystem(storageV2), isNot(same(oldPackSystem)));

      // Studio reloads from PacksV2 while local cache remains untouched.
      final v2Loaded = await fileSystem.getUserPacks(storageV2);
      expect(v2Loaded.map((f) => f.pathWithoutLeadingSlash), ['v2.bfly']);
      expect(await fileSystem.getUserPacks(), same(localCached));
    });
  });
}
