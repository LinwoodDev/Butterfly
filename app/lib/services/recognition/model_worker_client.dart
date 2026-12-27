import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:butterfly_api/butterfly_api.dart';
import 'package:web/web.dart' as web;

import 'model_archive.dart';

// compute() executes on the UI thread in Flutter Web. Offload the archive,
// checksum, protobuf validation and large IndexedDB operations together.
Future<JSAny> _request(JSAny message, [JSArrayBuffer? transfer]) async {
  final worker = web.Worker(
    Uri.parse(web.document.baseURI)
        .resolve('pkg/model_worker.js')
        .toString()
        .toJS,
  );
  final result = Completer<JSAny>();
  void fail(web.Event event) {
    if (!result.isCompleted) {
      result.completeError(StateError('Model worker failed'));
    }
  }

  try {
    worker
      ..onerror = fail.toJS
      ..onmessageerror = fail.toJS
      ..onmessage = ((web.MessageEvent event) {
        if (result.isCompleted) return;
        final data = event.data;
        if (data == null) {
          fail(event);
        } else if (data.isA<JSBoolean>()) {
          result.completeError(
            const FormatException('Unsupported handwriting model'),
          );
        } else {
          result.complete(data);
        }
      }).toJS
      ..postMessage(message, [?transfer].toJS);
    return await result.future.timeout(const Duration(minutes: 2));
  } finally {
    worker.terminate();
  }
}

Future<InstalledModel> install(
  Uint8List bytes, {
  bool transferOwnership = false,
}) async {
  final view = bytes.toJS;
  final buffer = view.toDart.buffer;
  final transfer = transferOwnership && bytes.length == buffer.lengthInBytes;
  final reply = await _request(view, transfer ? buffer.toJS : null) as JSString;
  return InstalledModel.fromJson(jsonDecode(reply.toDart));
}

Future<LoadedModel> load(String id) async {
  final reply = (await _request(id.toJS) as JSArray<JSAny>).toDart;
  final profile = HandwritingModel.fromJson(
    jsonDecode((reply[0] as JSString).toDart),
  );
  return (profile: profile, weights: (reply[1] as JSUint8Array).toDart);
}
