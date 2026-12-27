import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

// Workers have indexedDB but no window.
@JS('indexedDB')
external web.IDBFactory get _indexedDB;

// Match RecognitionModelStore's KeyFileSystem configuration. Its index stays
// in the same store. Only model files bypass the List<int> conversion.
const _store = 'models';

Future<web.IDBDatabase> _open() {
  final ready = Completer<web.IDBDatabase>();
  final request = _indexedDB.open('butterfly-models.db', 1);
  request.onupgradeneeded = ((web.Event _) {
    final db = request.result as web.IDBDatabase;
    db.createObjectStore(_store);
    db.createObjectStore('models-data');
  }).toJS;
  request.onerror = ((web.Event _) {
    ready.completeError(
      StateError(request.error?.message ?? 'Cannot open model storage'),
    );
  }).toJS;
  request.onsuccess = ((web.Event _) {
    ready.complete(request.result as web.IDBDatabase);
  }).toJS;
  return ready.future;
}

Future<JSAny?> _request(
  String mode,
  web.IDBRequest Function(web.IDBObjectStore) start,
) async {
  final db = await _open();
  try {
    final tx = db.transaction(_store.toJS, mode);
    final request = start(tx.objectStore(_store));
    // A successful put can still be rolled back, e.g. if the quota is exceeded.
    final done = Completer<JSAny?>();
    tx.oncomplete = ((web.Event _) => done.complete(request.result)).toJS;
    tx.onabort = ((web.Event _) {
      done.completeError(
        StateError(tx.error?.message ?? 'Model transaction aborted'),
      );
    }).toJS;
    return await done.future;
  } finally {
    db.close();
  }
}

Future<Uint8List?> readModel(String key) async {
  final result = await _request('readonly', (store) => store.get(key.toJS));
  if (result == null) return null;
  if (result.isA<JSUint8Array>()) return (result as JSUint8Array).toDart;
  if (result.isA<JSArrayBuffer>()) {
    return (result as JSArrayBuffer).toDart.asUint8List();
  }
  throw const FormatException('Unexpected model storage type');
}

Future<void> writeModel(String key, Uint8List bytes) async {
  await _request('readwrite', (store) => store.put(bytes.toJS, key.toJS));
}
