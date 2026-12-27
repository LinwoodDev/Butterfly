import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:test/test.dart';

void main() {
  const model = HandwritingModel(
    vocabulary: ['ä', '', '漢', ' '],
    blankIndex: 1,
    height: 64,
    maxWidth: 1024,
    widthMultiple: 4,
    mean: 0,
    std: 1,
    invert: true,
    languages: ['de', 'zh'],
    license: 'Apache-2.0',
  );
  const metadata = FileMetadata(type: NoteFileType.model, name: 'Test');
  final weights = Uint8List.fromList([0x08, 0x07, 0x12, 0x00]);
  final empty = NoteData(Archive()).setMetadata(metadata);

  test('the CTC profile is independent of the model format', () {
    final alternative = model.copyWith(format: 'other');
    final file = empty.setHandwritingModel(alternative, weights);
    final reopened = NoteData.fromData(file.exportAsBytes());
    expect(reopened.getHandwritingModel()!.format, 'other');
    expect(reopened.getAsset('BFLY/model.bin'), weights);
  });

  test('model archive round trips and displays without a document page', () {
    final data = empty.setHandwritingModel(model, weights);
    final file = NoteFile(data.exportAsBytes());
    final display = file.display()!;
    expect(display.type, NoteFileType.model);
    expect(display.name, 'Test');
    expect(display.getHandwritingModel(), model);
    final reopened = file.load()!;
    expect(reopened.getPage(), isNull);
    expect(reopened.getModelWeights(), weights);
    expect(reopened.getHandwritingModel(), model);
    expect(
      () => NoteData(Archive()).setBundledPack(reopened),
      throwsArgumentError,
    );
  });

  test('rejects missing data and prevents mixing models into other files', () {
    expect(empty.getHandwritingModel(), isNull);
    expect(empty.getModelWeights(), isNull);
    expect(
      () => empty.setHandwritingModel(model, Uint8List(0)),
      throwsArgumentError,
    );
    final pack = empty
        .setHandwritingModel(model, weights)
        .setMetadata(metadata.copyWith(type: NoteFileType.pack));
    expect(pack.getHandwritingModel(), isNull);
    expect(pack.getModelWeights(), isNull);
    expect(() => pack.setHandwritingModel(model, weights), throwsStateError);
  });

  test('malformed manifests are ignored', () {
    final data = empty.setAsset(
      kModelManifestArchiveFile,
      utf8.encode('{"profile":"unknown"}'),
    );
    expect(data.getHandwritingModel(), isNull);
  });
}
