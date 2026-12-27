import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'runtime.dart';

extension on JSTypedArray {
  external JSArrayBuffer get buffer;
  external int get byteLength;
  external JSTypedArray slice();

  // Only the current request owns a complete weights or input buffer. A view
  // into an archive must not detach the rest of that archive. Use the actual
  // JS buffer after toJS, which may have cloned Dart-managed memory on Wasm.
  JSTypedArray get transferable =>
      buffer.isA<JSArrayBuffer>() && byteLength == buffer.toDart.lengthInBytes
      ? this
      : slice();
}

Future<RecognitionRuntime> openRuntime(Uint8List weights) async {
  final runtime = _WebRuntime();
  try {
    final model = weights.toJS.transferable;
    await runtime._send(model, model.buffer);
    return runtime;
  } catch (_) {
    await runtime.close();
    rethrow;
  }
}

class _WebRuntime implements RecognitionRuntime {
  final _worker = web.Worker(
    Uri.parse(web.document.baseURI).resolve('recognition.js').toString().toJS,
    web.WorkerOptions(type: 'module'),
  );

  // As on native, the caller sends one line at a time and closes on failure.
  Future<JSAny?> _send(JSAny request, JSArrayBuffer buffer) {
    final reply = Completer<JSAny?>();
    void fail(web.Event event) {
      if (!reply.isCompleted) {
        reply.completeError(StateError('Could not run handwriting worker'));
      }
    }

    _worker
      ..onerror = fail.toJS
      ..onmessageerror = fail.toJS
      ..onmessage = ((web.MessageEvent event) {
        if (reply.isCompleted) return;
        final data = event.data;
        if (data.isA<JSString>()) {
          reply.completeError(StateError((data as JSString).toDart));
        } else {
          reply.complete(data);
        }
      }).toJS
      ..postMessage(request, [buffer].toJS);
    return reply.future.timeout(const Duration(minutes: 1));
  }

  @override
  Future<({Float32List data, List<int> shape})> run(
    Float32List input,
    List<int> shape,
  ) async {
    final values = input.toJS.transferable;
    final response = await _send(
      <JSAny>[values, shape.map((dim) => dim.toJS).toList().toJS].toJS,
      values.buffer,
    );
    final result = (response as JSArray<JSAny>).toDart;
    return (
      data: (result.first as JSFloat32Array).toDart,
      shape: (result.last as JSArray<JSNumber>).toDart
          .map((n) => n.toDartInt)
          .toList(),
    );
  }

  @override
  Future<void> close() async => _worker.terminate();
}
