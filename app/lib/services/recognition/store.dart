import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:path_provider/path_provider.dart';
import 'package:synchronized/synchronized.dart';

import 'model_archive.dart';
import 'model_worker_stub.dart'
    if (dart.library.js_interop) 'model_worker_client.dart'
    as worker;

export 'model_archive.dart' show InstalledModel, LoadedModel;

/// Local to this installation, independent of document storage and sync.
/// On the web the same KeyFileSystem API stores the files in IndexedDB.
class RecognitionModelStore {
  static final changes = ValueNotifier(0);
  static const _index = '/index.json';
  static final _lock = Lock();
  static final _local = KeyFileSystem.fromPlatform(
    FileSystemConfig(
      storeName: 'models',
      database: 'butterfly-models.db',
      databaseVersion: 1,
      getDirectory: (_) async {
        final directory = await getApplicationSupportDirectory();
        return '${directory.path.replaceAll('\\', '/')}/Models';
      },
    ),
  );

  final KeyFileSystem _files;
  final bool _useWorker;
  RecognitionModelStore({KeyFileSystem? fileSystem})
    : _useWorker = kIsWeb && fileSystem == null,
      _files = fileSystem ?? _local;

  /// Preferred model first. The picker only reads display metadata, never
  /// the model weights or vocabulary.
  Future<List<InstalledModel>> list() async {
    final bytes = await _files.getFile(_index);
    if (bytes == null) return [];
    final entries = jsonDecode(utf8.decode(bytes)) as List;
    return entries
        .cast<Map<String, dynamic>>()
        .map(InstalledModel.fromJson)
        .toList();
  }

  Future<void> _save(List<InstalledModel> models) async {
    await _files.updateFile(_index, utf8.encode(jsonEncode(models)));
    changes.value++;
  }

  Future<void> setDefault(String id) => _lock.synchronized(() async {
    final models = await list();
    final index = models.indexWhere((model) => model.id == id);
    if (index < 0) throw StateError('Unknown model');
    if (index == 0) return;
    models.insert(0, models.removeAt(index));
    await _save(models);
  });

  /// Use [transferOwnership] for fresh picker buffers only. Browser workers
  /// can take ownership of these bytes and detach them from the caller.
  Future<InstalledModel> importModel(
    Uint8List bytes, {
    bool transferOwnership = false,
  }) async {
    if (bytes.length > maxArchiveSize) {
      throw const FormatException('Model file too large');
    }
    return _lock.synchronized(() async {
      final models = await list();
      final model = _useWorker
          ? await worker.install(bytes, transferOwnership: transferOwnership)
          : await compute(inspectModel, bytes);
      final path = modelPath(model.id);
      if (!_useWorker) await _files.updateFile(path, bytes);
      // Reimporting also replaces a missing or corrupted installation.
      if (models.any((entry) => entry.id == model.id)) {
        changes.value++;
        return model;
      }
      try {
        await _save([...models, model]);
      } catch (_) {
        await _files.deleteFile(path);
        rethrow;
      }
      return model;
    });
  }

  Future<LoadedModel> load(String id) async {
    if (_useWorker) return worker.load(id);
    final bytes = await _files.getFile(modelPath(id));
    if (bytes == null) throw StateError('Model not installed');
    return compute(decodeModel, (id, bytes));
  }

  Future<void> delete(String id) => _lock.synchronized(() async {
    final models = await list();
    if (!models.any((entry) => entry.id == id)) return;
    await _files.deleteFile(modelPath(id));
    models.removeWhere((entry) => entry.id == id);
    await _save(models);
  });
}
