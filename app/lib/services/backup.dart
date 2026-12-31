import 'dart:async';

import 'package:archive/archive.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/services/logger.dart';
import 'package:flutter/foundation.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:path/path.dart' as p;

typedef BackupProgressCallback = void Function(double progress);

bool isBackupDue(DateTime? lastBackup, DateTime now, Duration interval) {
  if (lastBackup == null) return true;
  return !lastBackup.add(interval).isAfter(now);
}

String backupFileName(DateTime date) {
  final localDate = date.toLocal();
  final month = localDate.month.toString().padLeft(2, '0');
  final day = localDate.day.toString().padLeft(2, '0');
  final hour = localDate.hour.toString().padLeft(2, '0');
  final minute = localDate.minute.toString().padLeft(2, '0');
  final second = localDate.second.toString().padLeft(2, '0');
  return 'Butterfly-${localDate.year}-$month-${day}_$hour-$minute-$second.zip';
}

Future<Uint8List> createButterflyDataArchive(
  ButterflyFileSystem fileSystem, {
  bool documents = true,
  bool packs = true,
  bool templates = true,
  BackupProgressCallback? onProgress,
  String? backupDirectory,
}) async {
  if (!documents && !packs && !templates) {
    throw ArgumentError('At least one data category must be selected');
  }

  final output = OutputMemoryStream();
  final encoder = ZipEncoder()..startEncode(output);
  final selectedCategories = [documents, packs, templates].where((e) => e);
  final useCategoryDirectories = selectedCategories.length > 1;
  final collections = {
    if (packs) 'Packs': fileSystem.buildPackSystem().fileSystem,
    if (templates) 'Templates': fileSystem.buildTemplateSystem().fileSystem,
  };
  final keys = {
    for (final MapEntry(key: name, value: system) in collections.entries)
      name: system is KeyDirectoryFileSystem
          ? await system.getKeys(strict: true)
          : await system.getKeys(),
  };
  final totalTasks =
      (documents ? 1 : 0) +
      keys.values.fold<int>(0, (total, files) => total + files.length) +
      1;
  var completedTasks = 0;
  void completeTask() => onProgress?.call(++completedTasks / totalTasks);

  Future<bool> isPreviousBackup(GeneralFileSystem system, String path) async {
    if (backupDirectory == null ||
        !_backupName.hasMatch(p.posix.basename(path))) {
      return false;
    }
    final absolute = await system.getAbsolutePath(path);
    return p.equals(backupDirectory, p.dirname(absolute));
  }

  onProgress?.call(0);
  if (documents) {
    final system = fileSystem.buildDocumentSystem().fileSystem;
    final prefix = useCategoryDirectories ? 'Documents/' : '';
    await for (final entry in system.walk()) {
      final path = '$prefix${entry.pathWithoutLeadingSlash}';
      if (entry is RawFileSystemDirectory) {
        if (path.isNotEmpty) {
          encoder.add(
            ArchiveFile.directory(path.endsWith('/') ? path : '$path/'),
          );
        }
      } else {
        if (await isPreviousBackup(system, entry.path)) continue;
        final file = await system.readAsset(entry.path);
        if (file is! RawFileSystemFile || file.data == null) {
          throw StateError('Cannot read document ${entry.path}');
        }
        encoder.add(ArchiveFile.bytes(path, file.data!));
      }
    }
    completeTask();
  }
  for (final entry in collections.entries) {
    final prefix = useCategoryDirectories ? '${entry.key}/' : '';
    for (final key in keys[entry.key]!) {
      final system = entry.value;
      if (system is! KeyDirectoryFileSystem ||
          !await isPreviousBackup(system.fileSystem, key)) {
        final data = await system.getFile(key);
        if (data == null) throw StateError('Cannot read ${entry.key}/$key');
        encoder.add(
          ArchiveFile.bytes(
            '$prefix${system.normalizeRelativePath(key)}',
            data,
          ),
        );
      }
      completeTask();
    }
  }

  encoder.endEncode();
  completeTask();
  return Uint8List.fromList(output.getBytes());
}

final _backupName = RegExp(
  r'^Butterfly-\d{4}-\d{2}-\d{2}_\d{2}-\d{2}-\d{2}\.zip$',
);

class BackupService(
  final ButterflyFileSystem fileSystem, {
  final DateTime Function() _now = DateTime.now,
}) {
  Timer? _timer;
  StreamSubscription<ButterflySettings>? _settingsSubscription;
  final _activeBackups = <String, Future<String>>{};
  bool _disposed = false;

  this {
    _settingsSubscription = fileSystem.settingsCubit.stream.listen(
      _configureSchedule,
    );
    _configureSchedule(fileSystem.settingsCubit.state);
  }

  bool get isRunning => _activeBackups.isNotEmpty;

  Future<String> backupNow() async {
    if (kIsWeb) {
      throw UnsupportedError('Backups are not supported on the web');
    }
    final settings = fileSystem.settingsCubit.state;
    final storage = settings.getRemote(settings.backupRemote);
    if (storage == null) {
      throw StateError('No backup connection selected');
    }
    final id = storage.identifier;
    return _activeBackups.putIfAbsent(
      id,
      () => _createBackup(storage).whenComplete(() {
        _activeBackups.remove(id);
        final current = fileSystem.settingsCubit.state;
        if (!isRunning && current.backupRemote != id) {
          _configureSchedule(current);
        }
      }),
    );
  }

  Future<String> _createBackup(ExternalStorage storage) async {
    final createdAt = _now();
    final backupSystem = fileSystem.buildBackupSystem(storage);
    final bytes = await createButterflyDataArchive(
      fileSystem,
      backupDirectory: storage is LocalStorage
          ? await backupSystem.getDirectory()
          : null,
    );
    final fileName = backupFileName(createdAt);
    await backupSystem.initialize();
    await backupSystem.updateFile(fileName, bytes, forceSync: true);
    final current = fileSystem.settingsCubit.state;
    if (current.backupRemote == storage.identifier &&
        current.getRemote(storage.identifier) != null) {
      await fileSystem.settingsCubit.updateLastBackup(createdAt.toUtc());
    }
    talker.info('Created backup $fileName on ${storage.identifier}');
    return fileName;
  }

  bool _isScheduled(String id) {
    final current = fileSystem.settingsCubit.state;
    return !_disposed &&
        !kIsWeb &&
        current.automaticBackup &&
        current.backupRemote == id &&
        current.getRemote(id) != null;
  }

  void _configureSchedule(ButterflySettings settings) {
    _timer?.cancel();
    _timer = null;
    final id = settings.backupRemote;
    if (!_isScheduled(id)) return;
    final now = _now();
    final interval = Duration(minutes: settings.backupIntervalMinutes);
    if (isBackupDue(settings.lastBackup, now, interval)) {
      if (!isRunning) unawaited(_runScheduledBackup(id));
      return;
    }

    final nextBackup = settings.lastBackup!.add(interval);
    _timer = Timer(nextBackup.difference(now), () => _runScheduledBackup(id));
  }

  Future<void> _runScheduledBackup(String id) async {
    if (!_isScheduled(id)) return;
    try {
      await backupNow();
    } catch (error, stackTrace) {
      talker.error('Failed to create scheduled backup', error, stackTrace);
      if (_isScheduled(id)) {
        _timer?.cancel();
        _timer = Timer(const Duration(hours: 1), () => _runScheduledBackup(id));
      }
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    _settingsSubscription?.cancel();
    _settingsSubscription = null;
  }
}
