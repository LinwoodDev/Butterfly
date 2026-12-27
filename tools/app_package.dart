import 'dart:convert';
import 'dart:io';

/// Resolve both pinned and locally overridden packages used by the app.
Directory appPackage(Directory app, String name) {
  final config = File.fromUri(
    app.uri.resolve('.dart_tool/package_config.json'),
  );
  if (!config.existsSync()) {
    throw StateError('Run "flutter pub get" in app first.');
  }
  final packages = jsonDecode(config.readAsStringSync())['packages'] as List;
  final package = packages.singleWhere((entry) => entry['name'] == name);
  return Directory.fromUri(config.uri.resolve(package['rootUri'] as String));
}
