import 'package:butterfly/services/sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';

void main() {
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
}
