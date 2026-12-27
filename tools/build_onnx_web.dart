import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'app_package.dart';

// Pin npm's published integrity value. Ship only the CPU WASM backend.
const _version = '1.23.2';
const _integrity =
    'T09JUtMn+CZLk3mFwqiH0lgQf+4S7+oYHHtk6uhaYAAJI95bTcKi5bOOZYwORXfS/RLZCjDDEXGWIuOCAFlEjg==';
const _runtimeFiles = [
  'ort.wasm.min.mjs',
  'ort-wasm-simd-threaded.mjs',
  'ort-wasm-simd-threaded.wasm',
];
const _modelWorker = 'model_worker.js';
const onnxWebFiles = [..._runtimeFiles, _modelWorker, 'recognition.js'];

Future<void> main() async {
  final app = Directory.fromUri(Platform.script.resolve('../app/'));
  final cache = Directory.fromUri(app.uri.resolve('.dart_tool/'));
  await prepareOnnxWeb(cache);
  await buildOnnxWeb(app: app, cache: cache);
}

File _archive(Directory cache) =>
    File('${cache.path}/onnxruntime-web-$_version.tgz');

void _verify(List<int> bytes) {
  if (base64Encode(sha512.convert(bytes).bytes) != _integrity) {
    throw StateError('ONNX Runtime Web failed its integrity check.');
  }
}

Future<void> prepareOnnxWeb(Directory cache) async {
  final archive = _archive(cache);
  if (archive.existsSync()) return;
  final uri = Uri.parse(
    'https://registry.npmjs.org/onnxruntime-web/-/onnxruntime-web-$_version.tgz',
  );
  final bytes = await http.readBytes(uri);
  _verify(bytes);
  await cache.create(recursive: true);
  await archive.writeAsBytes(bytes);
}

/// Also runs during offline builds, after generated web assets are cleaned.
Future<void> buildOnnxWeb({
  required Directory app,
  required Directory cache,
  Map<String, String>? environment,
}) async {
  final output = Directory.fromUri(app.uri.resolve('web/pkg/'));
  await output.create(recursive: true);
  final handwriting = appPackage(app, 'lw_handwriting');
  await File.fromUri(
    handwriting.uri.resolve('web/recognition.js'),
  ).copy(output.uri.resolve('recognition.js').toFilePath());

  // Compile outside the served tree to keep dart2js dependency files (which
  // include local paths) out of the web release and the offline cache.
  final compiler = await Process.start(
    Platform.resolvedExecutable,
    [
      'compile',
      'js',
      '-O2',
      '--no-source-maps',
      '--packages=.dart_tool/package_config.json',
      'lib/services/recognition/model_worker.dart',
      '-o',
      '.dart_tool/$_modelWorker',
    ],
    workingDirectory: app.path,
    environment: environment,
    includeParentEnvironment: environment == null,
    mode: ProcessStartMode.inheritStdio,
  );
  if (await compiler.exitCode != 0) {
    throw StateError('Failed to compile the handwriting model worker.');
  }
  await File.fromUri(
    app.uri.resolve('.dart_tool/$_modelWorker'),
  ).copy(output.uri.resolve(_modelWorker).toFilePath());

  final bytes = await _archive(cache).readAsBytes();
  _verify(bytes);
  final package = TarDecoder().decodeBytes(gzip.decode(bytes));
  for (final name in _runtimeFiles) {
    final file = package.findFile('package/dist/$name')!;
    await File.fromUri(output.uri.resolve(name)).writeAsBytes(file.content);
  }
}
