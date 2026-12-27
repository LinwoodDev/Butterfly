import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:path_provider/path_provider.dart';
import 'package:synchronized/synchronized.dart';

/// Rebuildable snapshots for unencrypted documents. Document paths and model
/// identifiers stay out of filenames. Only line hashes and text are stored.
class HandwritingCache {
  static final instance = HandwritingCache._(
    KeyFileSystem.fromPlatform(
      FileSystemConfig(
        storeName: 'handwriting',
        database: 'butterfly-handwriting-cache.db',
        databaseVersion: 1,
        getDirectory: (_) async {
          final directory = await getApplicationCacheDirectory();
          return '${directory.path.replaceAll('\\', '/')}/Handwriting';
        },
      ),
    ),
  );

  final KeyFileSystem _files;
  final _lock = Lock();
  final generation = ValueNotifier(0);

  HandwritingCache._(this._files);
  factory HandwritingCache({KeyFileSystem? fileSystem}) =>
      fileSystem == null ? instance : HandwritingCache._(fileSystem);

  String _hash(String id) => sha256.convert(utf8.encode(id)).toString();
  String _marker(String documentId) => '/${_hash(documentId)}.active';
  String _snapshot(String documentId, String modelId) =>
      '/${_hash(documentId)}-${_hash(modelId)}.json';

  // Keep the activation marker independent of the model so that switching
  // models does not require scanning the entire cache on document open.
  Future<bool> hasDocument(String documentId) => _lock.synchronized(() async {
    try {
      return await _files.hasKey(_marker(documentId));
    } on Exception {
      return false;
    }
  });

  Future<Map<String, String>?> read(String documentId, String modelId) =>
      _lock.synchronized(() async {
        try {
          final bytes = await _files.getFile(_snapshot(documentId, modelId));
          if (bytes == null) return null;
          final data = jsonDecode(utf8.decode(bytes));
          if (data is! Map<String, dynamic> ||
              data.values.any((text) => text is! String)) {
            return null;
          }
          return data.cast<String, String>();
        } on Exception {
          // A damaged or evicted entry can be recognized again.
          return null;
        }
      });

  Future<void> write(
    String documentId,
    String modelId,
    Map<String, String> textByLineHash, {
    int? generation,
  }) {
    final started = generation ?? this.generation.value;
    return _lock.synchronized(() async {
      if (started != this.generation.value) return;
      try {
        await _files.updateFile(
          _snapshot(documentId, modelId),
          utf8.encode(jsonEncode(textByLineHash)),
        );
        final marker = _marker(documentId);
        if (!await _files.hasKey(marker)) {
          await _files.updateFile(marker, Uint8List(0));
        }
      } on Exception {
        // Search still works in memory when local storage is unavailable.
      }
    });
  }

  /// Remove every model's snapshot when a document becomes encrypted.
  Future<void> removeDocument(String documentId) =>
      _lock.synchronized(() async {
        final prefix = '/${_hash(documentId)}-';
        final marker = _marker(documentId);
        for (final key in await _files.getKeys()) {
          if (key == marker || key.startsWith(prefix)) {
            await _files.deleteFile(key);
          }
        }
      });

  Future<void> clear() {
    // Queue deletion behind any in-flight writes before notifying listeners.
    // New reads started by listeners will then see the cleared store.
    final pending = _lock.synchronized(_files.reset);
    generation.value++;
    return pending;
  }
}
