import 'dart:typed_data';

import 'model_archive.dart';

Future<InstalledModel> install(
  Uint8List bytes, {
  bool transferOwnership = false,
}) => throw UnsupportedError('Web only');
Future<LoadedModel> load(String id) => throw UnsupportedError('Web only');
