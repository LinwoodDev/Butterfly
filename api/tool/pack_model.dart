import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:crypto/crypto.dart';

import 'kraken.dart';

const _usage = '''
dart run tool/pack_model.dart "Display name" model.json model.onnx output.bfly [LICENSE [NOTICE]]
dart run tool/pack_model.dart --kraken codec.json htr-small-fp32.onnx output.bfly LICENSE
dart run tool/pack_model.dart --xournal-ink config.json model.onnx output.bfly [LICENSE [NOTICE]]
dart run tool/pack_model.dart --de-htr-v2 config.json model-fp32.onnx output.bfly [LICENSE [NOTICE]]''';

void main(List<String> args) {
  if (args.length < 4 ||
      args.length > 6 ||
      (args.first == '--kraken' && args.length != 5) ||
      args.first.trim().isEmpty ||
      !args[3].toLowerCase().endsWith('.bfly')) {
    stderr.writeln(_usage);
    exitCode = 64;
    return;
  }
  try {
    final config = File(args[1]).readAsBytesSync();
    final weights = File(args[2]).readAsBytesSync();
    final ((model, payload), name, author, version) = switch (args.first) {
      '--kraken' => (
        convertKraken(config, weights),
        'PP-OCRv6 • Multilingual',
        'Benjamin Kiessling',
        'a1407c6',
      ),
      '--de-htr-v2' => (
        (_germanModel(config, weights), weights),
        'DE·HTR v2',
        'naeyn',
        '2.0.0',
      ),
      '--xournal-ink' => (
        (_strokeModel(config, weights), weights),
        'Xournal++ Online HTR',
        'PellelNitram',
        '8617596',
      ),
      _ => (
        (
          HandwritingModel.fromJson(
            jsonDecode(utf8.decode(config)) as Map<String, dynamic>,
          ),
          weights,
        ),
        args.first.trim(),
        '',
        '',
      ),
    };
    final metadata = FileMetadata(
      fileVersion: kFileVersion,
      type: NoteFileType.model,
      name: name,
      author: author,
      version: version,
    );
    var data = NoteData(Archive())
        .setMetadata(metadata)
        .setHandwritingModel(model, payload);
    if (args.length >= 5) {
      data = data.setAsset('LICENSE', File(args[4]).readAsBytesSync());
    }
    if (args.first == '--kraken') {
      data = data.setAsset('NOTICE', utf8.encode(krakenNotice));
    } else if (args.length == 6) {
      data = data.setAsset('NOTICE', File(args[5]).readAsBytesSync());
    }
    // Pens and search caches reference the hash of the whole ZIP. Do not
    // change that ID just because the same files were packaged another day.
    final bytes = ZipEncoder().encodeBytes(
      data.export(),
      modified: DateTime.utc(1970),
    );
    final output = File(args[3]);
    output.createSync(exclusive: true);
    output.writeAsBytesSync(bytes);
    stdout.writeln('Created ${output.path} (${bytes.length} bytes)');
  } on TypeError {
    stderr.writeln('Invalid model manifest. See tool/README.md.');
    exitCode = 1;
  } on Object catch (error) {
    stderr.writeln(error);
    exitCode = 1;
  }
}

// The upstream config omits the blank from the alphabet and normalizes
// inside the graph. Only apply this conversion to the published FP32 pair.
HandwritingModel _germanModel(Uint8List config, Uint8List weights) {
  if (sha256.convert(config).toString() !=
          '4ebd69d9d27b398ea3997b031318accc13123f6a8950def1fedc6e364cb758fa' ||
      sha256.convert(weights).toString() !=
          '68b46411b8236b44d0d98865909d217ef13b41f12db769993c67eeb8d6e8c45a') {
    throw const FormatException(
      'Expected DE·HTR v2 config.json and model-fp32.onnx',
    );
  }
  final settings = jsonDecode(utf8.decode(config)) as Map<String, dynamic>;
  return HandwritingModel(
    vocabulary: ['', ...(settings['alphabet'] as String).split('')],
    height: settings['image_height'] as int,
    maxWidth: settings['max_width'] as int,
    widthMultiple: settings['output_stride'] as int,
    mean: 0,
    std: 1,
    languages: const ['de'],
    license: 'Apache-2.0',
  );
}

// Xournal++ Online HTR uses the final class for the CTC blank.
HandwritingModel _strokeModel(Uint8List config, Uint8List weights) {
  if (sha256.convert(config).toString() !=
          '53c678a79144b0ce6df8ff75eecc1e3cd5e6d3a5fa80f3594377fccda11a78dc' ||
      sha256.convert(weights).toString() !=
          '15ca7042c844bc9dc3aa00815cbcba1cf6b4a98aa17a280e639a353637f28e2b') {
    throw const FormatException(
      'Expected Xournal++ Online HTR config.json and model.onnx',
    );
  }
  final settings = jsonDecode(utf8.decode(config)) as Map<String, dynamic>;
  final charset = (settings['charset'] as List).cast<String>();
  final features = settings['features'] as Map<String, dynamic>;
  return HandwritingModel(
    profile: 'ctc-strokes-v1',
    vocabulary: [...charset, ''],
    blankIndex: charset.length,
    pointsPerUnit: (features['points_per_unit'] as num).toInt(),
    height: 1,
    maxWidth: 8192,
    languages: const ['en'],
    license: 'MIT',
  );
}
