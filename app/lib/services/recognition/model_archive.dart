import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:crypto/crypto.dart';

import 'runtime.dart';

class const InstalledModel({
  required final String id,
  required final String name,
  required final int size,
  required final List<String> languages,
  final String license = '',
}) {
  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'size': size,
    'languages': languages,
    'license': license,
  };

  static InstalledModel fromJson(Map<String, dynamic> json) => InstalledModel(
    id: json['id'] as String,
    name: json['name'] as String,
    size: json['size'] as int,
    languages: List<String>.from(json['languages'] as List),
    license: json['license'] as String,
  );
}

typedef LoadedModel = ({HandwritingModel profile, Uint8List weights});

const maxArchiveSize = 128 * 1024 * 1024;

// Never use a model's display name or an arbitrary caller-supplied path.
String modelPath(String id) {
  if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(id)) {
    throw ArgumentError.value(id, 'id');
  }
  return '/$id.bfly';
}

InstalledModel inspectModel(Uint8List bytes) {
  final (name, model) = _readModel(bytes);
  validateModelPayload(model.profile, model.weights);
  return InstalledModel(
    id: sha256.convert(bytes).toString(),
    name: name,
    size: bytes.length,
    languages: model.profile.languages,
    license: model.profile.license,
  );
}

LoadedModel decodeModel((String, Uint8List) request) {
  final (id, bytes) = request;
  if (bytes.length > maxArchiveSize || sha256.convert(bytes).toString() != id) {
    throw const FormatException('Stored model is damaged');
  }
  return _readModel(bytes).$2;
}

(String, LoadedModel) _readModel(Uint8List bytes) {
  try {
    return _parseArchive(bytes);
  } on RangeError {
    throw const FormatException('Malformed model archive');
  }
}

(String, LoadedModel) _parseArchive(Uint8List bytes) {
  // ZipDecoder verifies CRCs on read. Inspect the entries before reading
  // their contents, removing names as we go to reject duplicate entries.
  final limits = {
    kModelWeightsArchiveFile: maxArchiveSize,
    kMetaArchiveFile: 64 * 1024,
    kModelManifestArchiveFile: 4 * 1024 * 1024,
    'LICENSE': 256 * 1024,
    'NOTICE': 256 * 1024,
  };
  final archive = ZipDecoder().decodeBytes(
    bytes,
    verify: true,
    callback: (entry) {
      final maxSize = limits.remove(entry.name);
      if (maxSize == null ||
          entry.size > maxSize ||
          entry.isDirectory ||
          entry.symbolicLink != null) {
        throw const FormatException('Unexpected or oversized model data');
      }
    },
  );
  final data = NoteData(archive);
  final model = data.getHandwritingModel();
  final name = data.name?.trim() ?? '';
  final weights = data.getModelWeights();
  if (name.isEmpty ||
      model == null ||
      !supportsModelFormat(model.format) ||
      weights == null) {
    throw const FormatException('Invalid handwriting model');
  }
  return (name, (profile: model, weights: weights));
}
