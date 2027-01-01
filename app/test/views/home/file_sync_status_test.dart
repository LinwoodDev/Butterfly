import 'dart:async';

import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/services/sync.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/views/files/list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

class _Service extends Mock implements SyncService {}

class _Sync extends Mock implements RemoteSync {}

void main() {
  testWidgets('a pinned folder only shows a check for known clean documents', (
    tester,
  ) async {
    const remote = DavRemoteStorage(
      username: 'test',
      url: 'https://one.invalid',
      pinnedPaths: {
        'documents': ['/'],
      },
    );
    final time = DateTime.utc(2025);
    SyncFile file(String name, {bool changed = false}) => SyncFile(
      isDirectory: false,
      location: AssetLocation(
        path: '/A/B/$name.bfly',
        remote: remote.identifier,
      ),
      localLastModified: changed ? time.add(const Duration(minutes: 5)) : time,
      remoteLastModified: time,
      syncedLastModified: time,
    );
    final settings = MockSettingsCubit();
    final service = _Service();
    final sync = _Sync();
    final states = StreamController<RemoteSyncState>();
    addTearDown(states.close);
    when(() => settings.state)
        .thenReturn(const ButterflySettings(connections: [remote]));
    when(() => settings.stream).thenAnswer((_) => const Stream.empty());
    when(() => service.getSync(remote.identifier)).thenReturn(sync);
    when(() => sync.status).thenReturn(.synced);
    when(() => sync.stateStream).thenAnswer((_) => states.stream);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          LeapLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FileSyncStatusButton(
            remote: remote,
            location: AssetLocation(path: '/A/B', remote: remote.identifier),
            directory: true,
            syncService: service,
            settingsCubit: settings,
          ),
        ),
      ),
    );
    final l10n = AppLocalizations.of(
      tester.element(find.byType(FileSyncStatusButton)),
    );
    Future<void> check(
      RemoteSyncState state,
      String status, {
      bool pending = false,
    }) async {
      states.add(state);
      await tester.pumpAndSettle();
      final button = tester.widget<IconButton>(find.byType(IconButton));
      expect(button.tooltip, '${l10n.caches} · $status');
      expect(find.byType(Badge), pending ? findsOneWidget : findsNothing);
    }

    final changed = file('changed', changed: true);
    final synced = file('unchanged');
    const empty = RemoteSyncState(storage: remote);
    final clean = empty.copyWith(
      files: {
        .documents: [synced],
        .templates: [changed],
      },
    );
    await check(empty, l10n.notSynced);
    await check(empty.copyWith(lastError: 'scan failed'), l10n.error);
    await check(clean.copyWith(online: false), l10n.offline);
    for (final files in [
      [changed, synced],
      [synced, changed],
    ]) {
      await check(
        empty.copyWith(files: {.documents: files}),
        l10n.localLatest,
        pending: true,
      );
    }
    await check(
      clean.copyWith(
        operations: {
          .documents: [
            SyncOperation(.move, '/B', destination: '/A/B', status: .failed),
          ],
        },
      ),
      l10n.error,
      pending: true,
    );
    await check(clean, l10n.synced);
  });
}
