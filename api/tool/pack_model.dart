import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:args/args.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:lw_handwriting/lw_handwriting.dart' show validateModelPayload;

import 'kraken.dart';
import 'paddle.dart';

const _usage = '''
dart run tool/pack_model.dart <source> config weights.onnx output.bfly [LICENSE [NOTICE]] [options]
Source: a display name for a native model manifest, or one of
  --alphabet, --strokes, --kraken, --paddleocr''';

final _options = ArgParser()
  ..addOption('name')
  ..addOption('author')
  ..addOption('version')
  ..addOption('license', help: 'SPDX license identifier')
  ..addMultiOption('languages', help: 'Comma-separated language tags')
  ..addFlag('visual-order', help: 'Decode CTC tokens in visual order');

void main(List<String> args) {
  try {
    final source = args.firstOrNull?.trim() ?? '';
    final options = _options.parse(args.skip(1));
    final paths = options.rest;
    if (paths.length < 3 ||
        paths.length > 5 ||
        source.isEmpty ||
        !paths[2].toLowerCase().endsWith('.bfly')) {
      stderr.writeln('$_usage\n${_options.usage}');
      exitCode = 64;
      return;
    }
    final config = File(paths[0]).readAsBytesSync();
    final weights = File(paths[1]).readAsBytesSync();
    final output = File(paths[2]);
    final (profile, payload, suggestedName) = _convert(source, config, weights);
    final defaultName = suggestedName.isEmpty
        ? output.uri.pathSegments.last.replaceFirst(
            RegExp(r'\.bfly$', caseSensitive: false),
            '',
          )
        : suggestedName;
    final name = (options.option('name') ?? defaultName).trim();
    if (name.isEmpty || name.length > 256) {
      throw const FormatException('Expected a model name of 1–256 characters');
    }
    final model = profile.copyWith(
      license: options.option('license') ?? profile.license,
      languages: options.wasParsed('languages')
          ? options.multiOption('languages')
          : profile.languages,
      outputOrder: !options.wasParsed('visual-order')
          ? profile.outputOrder
          : options.flag('visual-order')
          ? HandwritingOutputOrder.visual
          : HandwritingOutputOrder.logical,
    );
    validateModelPayload(model, payload);
    final metadata = FileMetadata(
      fileVersion: kFileVersion,
      type: NoteFileType.model,
      name: name,
      author: options.option('author') ?? '',
      version: options.option('version') ?? '',
    );
    var data = NoteData(Archive())
        .setMetadata(metadata)
        .setHandwritingModel(model, payload);
    if (paths.length >= 4) {
      data = data.setAsset('LICENSE', File(paths[3]).readAsBytesSync());
    }
    if (paths.length == 5) {
      data = data.setAsset('NOTICE', File(paths[4]).readAsBytesSync());
    }
    // Pens and search caches reference the hash of the whole ZIP. Do not
    // change that ID just because the same files were packaged another day.
    final bytes = ZipEncoder().encodeBytes(
      data.export(),
      modified: DateTime.utc(1970),
    );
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

(HandwritingModel, Uint8List, String) _convert(
  String source,
  Uint8List config,
  Uint8List weights,
) {
  switch (source) {
    case '--kraken':
      final (model, payload) = convertKraken(config, weights);
      return (model, payload, '');
    case '--paddleocr':
      final (model, name) = packPaddle(config);
      return (model, weights, name);
  }
  final settings = jsonDecode(utf8.decode(config)) as Map<String, dynamic>;
  switch (source) {
    case '--alphabet':
      return (_alphabetModel(settings), weights, '');
    case '--strokes':
      return (_strokeModel(settings), weights, '');
    default:
      if (source.startsWith('--')) {
        throw FormatException('Unknown source $source');
      }
      return (HandwritingModel.fromJson(settings), weights, source);
  }
}

// Single-channel input scaled to [0, 1], with normalization inside the graph.
HandwritingModel _alphabetModel(Map<String, dynamic> settings) {
  final preprocessing = settings['preprocessing'];
  final alphabet = (settings['alphabet'] as String).runes;
  final blank = settings['blank_index'] as int;
  if (settings['input_channels'] != 1 ||
      preprocessing is! Map ||
      preprocessing['scale'] != 1 / 255 ||
      preprocessing['pad_value'] != 1 ||
      blank < 0 ||
      blank > alphabet.length) {
    throw const FormatException(
      'Unsupported grayscale preprocessing or blank index',
    );
  }
  return HandwritingModel(
    vocabulary: alphabet.map(String.fromCharCode).toList()..insert(blank, ''),
    blankIndex: blank,
    height: settings['image_height'] as int,
    maxWidth: settings['max_width'] as int,
    widthMultiple: settings['output_stride'] as int,
    mean: 0,
    std: 1,
  );
}

// Pen displacements and stroke starts, with a final CTC blank.
HandwritingModel _strokeModel(Map<String, dynamic> settings) {
  final charset = (settings['charset'] as List).cast<String>();
  final features = settings['features'] as Map<String, dynamic>;
  final density = features['points_per_unit'] as num;
  if (settings['num_classes'] != charset.length + 1 ||
      settings['input_channels'] != 3 ||
      density != density.toInt() ||
      charset.any((char) => char.isEmpty)) {
    throw const FormatException('Invalid stroke vocabulary or sampling rate');
  }
  if (features['channels'] case ['dx', 'dy', 'n']) {
    return HandwritingModel(
      profile: 'ctc-strokes-v1',
      vocabulary: [...charset, ''],
      blankIndex: charset.length,
      pointsPerUnit: density.toInt(),
      height: 1,
      maxWidth: 8192,
    );
  }
  throw const FormatException('Unsupported stroke features');
}
