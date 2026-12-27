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
  final String? profile,
}) {
  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'size': size,
    'languages': languages,
    'license': license,
    'profile': ?profile,
  };

  static InstalledModel fromJson(Map<String, dynamic> json) => InstalledModel(
    id: json['id'] as String,
    name: json['name'] as String,
    size: json['size'] as int,
    languages: List<String>.from(json['languages'] as List),
    license: json['license'] as String,
    profile: json['profile'] as String?,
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
  return InstalledModel(
    id: sha256.convert(bytes).toString(),
    name: name,
    size: bytes.length,
    languages: model.profile.languages,
    license: model.profile.license,
    profile: model.profile.profile,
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
    final data = openModelArchive(bytes);
    final name = data.name?.trim() ?? '';
    final profile = data.getHandwritingModel();
    if (name.isEmpty ||
        name.length > 256 ||
        profile == null ||
        !supportsModelFormat(profile.format)) {
      throw const FormatException('Invalid handwriting model');
    }
    final weights = data.getModelWeights();
    if (weights == null) throw const FormatException('Missing model weights');
    // Apply current limits even to models installed by previous versions.
    validateModelPayload(profile, weights);
    return (name, (profile: profile, weights: weights));
  } on RangeError {
    throw const FormatException('Malformed model archive');
  }
}

// Route model files through the same bounded reader before the general
// document decoder can expand a symlink or read oversized metadata.
bool hasModelEntries(Uint8List bytes) => ZipDirectory()
    .headers(InputMemoryStream(bytes), files: false)
    .any(
      (h) =>
          h.filename == kModelManifestArchiveFile ||
          h.filename == kModelWeightsArchiveFile,
    );

NoteData openModelArchive(Uint8List bytes) {
  if (bytes.length > maxArchiveSize) {
    throw const FormatException('Model file too large');
  }
  final limits = {
    kModelWeightsArchiveFile: maxArchiveSize,
    kMetaArchiveFile: 64 * 1024,
    kModelManifestArchiveFile: 4 * 1024 * 1024,
    'LICENSE': 256 * 1024,
    'NOTICE': 256 * 1024,
  };
  final archive = Archive();
  var remaining = maxArchiveSize;
  // ZipDecoder reads symlink targets before its callback. Walk headers
  // lazily instead, rejecting duplicates and special files before inflation.
  for (final header in ZipDirectory().headers(
    InputMemoryStream(bytes),
    verify: true,
  )) {
    final name = header.filename;
    final limit = limits.remove(name);
    final size = header.uncompressedSize;
    final kind = (header.externalFileAttributes >> 16) & 0xf000;
    if (limit == null ||
        size < 0 ||
        size > limit ||
        size > remaining ||
        (kind != 0 && kind != 0x8000) ||
        header.externalFileAttributes & 0x10 != 0 ||
        header.generalPurposeBitFlag & 1 != 0) {
      throw const FormatException('Unexpected or oversized model data');
    }
    remaining -= size;
    final file = header.file;
    if (file == null ||
        file.flags & 1 != 0 ||
        file.uncompressedSize != size ||
        file.unsupportedMethod != null ||
        (file.compressionMethod != CompressionType.none &&
            file.compressionMethod != CompressionType.deflate)) {
      throw const FormatException('Unsupported model entry');
    }
    // archive enforces the declared output size while inflating and checks CRC.
    file
      ..verify = true
      ..throwOnError = true;
    archive.add(ArchiveFile.file(name, size, file));
  }
  return NoteData(archive);
}
