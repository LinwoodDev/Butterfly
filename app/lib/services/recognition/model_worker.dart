// Compiled separately by tools/build_onnx_web.dart. No Flutter imports here.
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'model_archive.dart';
import 'model_db_web.dart';

@JS('self')
external web.DedicatedWorkerGlobalScope get _worker;

void main() {
  _worker.onmessage = ((web.MessageEvent event) async {
    try {
      final request = event.data!;
      if (request.isA<JSUint8Array>()) {
        final bytes = (request as JSUint8Array).toDart;
        final model = inspectModel(bytes);
        await writeModel(modelPath(model.id), bytes);
        _worker.postMessage(jsonEncode(model.toJson()).toJS);
      } else {
        final id = (request as JSString).toDart;
        final bytes = await readModel(modelPath(id));
        if (bytes == null) throw StateError('Model not installed');
        final data = decodeModel((id, bytes));
        final profile = jsonEncode(data.profile.toJson());
        final weights = data.weights;
        _worker.postMessage(
          <JSAny>[profile.toJS, weights.toJS].toJS,
          [weights.buffer.toJS].toJS,
        );
      }
    } on FormatException {
      _worker.postMessage(false.toJS);
    } catch (_) {
      _worker.postMessage(null);
    }
  }).toJS;
}
