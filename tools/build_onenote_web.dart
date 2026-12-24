import 'dart:convert';
import 'dart:io';

const oneNoteWebFiles = [
  'rust_lib_onenote_parser.js',
  'rust_lib_onenote_parser_bg.wasm',
];

Future<void> main() async {
  final app = Directory.fromUri(Platform.script.resolve('../app/'));
  final config = File.fromUri(
    app.uri.resolve('.dart_tool/package_config.json'),
  );
  if (!config.existsSync()) {
    throw StateError('Run "flutter pub get" in app first.');
  }
  final packages = jsonDecode(config.readAsStringSync())['packages'] as List;
  final parser = packages.singleWhere(
    (entry) => entry['name'] == 'onenote_parser',
  );
  await buildOneNoteWeb(
    app: app,
    parser: Directory.fromUri(config.uri.resolve(parser['rootUri'] as String)),
  );
}

/// Build the same module for local, container and offline releases.
Future<void> buildOneNoteWeb({
  required Directory app,
  required Directory parser,
  Map<String, String>? environment,
}) async {
  final crate = Directory.fromUri(parser.uri.resolve('rust/'));
  final output = Directory.fromUri(app.uri.resolve('web/pkg/'));
  final process = await Process.start(
    'wasm-pack',
    [
      'build',
      '--target',
      'web',
      '--release',
      '--no-typescript',
      '--no-pack',
      '--out-dir',
      output.absolute.path,
      '--',
      '--locked',
    ],
    workingDirectory: crate.path,
    environment: environment,
    includeParentEnvironment: environment == null,
    mode: ProcessStartMode.inheritStdio,
  );
  if (await process.exitCode != 0) {
    throw StateError('Failed to build the OneNote parser for web.');
  }
  for (final name in oneNoteWebFiles) {
    final file = File.fromUri(output.uri.resolve(name));
    if (!file.existsSync() || file.lengthSync() == 0) {
      throw StateError('The OneNote web build did not produce $name.');
    }
  }
}
