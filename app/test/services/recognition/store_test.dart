import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:butterfly/services/recognition/model_archive.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:crypto/crypto.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';

import 'onnx_fixture.dart';

NoteData _model(
  String name, {
  String character = 'a',
  String format = 'onnx',
}) =>
    NoteData(Archive())
        .setMetadata(FileMetadata(type: NoteFileType.model, name: name))
        .setHandwritingModel(
          HandwritingModel(
            vocabulary: ['', character],
            height: 2,
            maxWidth: 2,
            widthMultiple: 2,
            format: format,
            languages: const ['de', 'en'],
            license: 'MIT',
          ),
          flattenModel(),
        );

void main() {
  late MockKeyFileSystem files;
  late RecognitionModelStore store;

  setUp(() {
    files = MockKeyFileSystem();
    store = RecognitionModelStore(fileSystem: files);
  });

  test(
    'installation is content-addressed and survives reopening the store',
    () async {
      final bytes = _model('../Sample').exportAsBytes();
      final model = await store.importModel(bytes);
      expect(model.size, bytes.length);
      expect(model.languages, ['de', 'en']);
      expect(model.license, 'MIT');
      expect(model.name, '../Sample');
      expect((await store.importModel(bytes)).id, model.id);
      final reopened = RecognitionModelStore(fileSystem: files);
      expect((await reopened.list()).single.id, model.id);
      expect((await reopened.load(model.id)).weights, flattenModel());
      expect(await files.getKeys(), isNot(contains(contains('Sample'))));
      await expectLater(store.load('../Sample'), throwsArgumentError);
    },
  );

  test(
    'selection persists and deleting the preferred model picks another',
    () async {
      final models = await Future.wait([
        store.importModel(_model('Same name').exportAsBytes()),
        store.importModel(_model('Same name', character: 'b').exportAsBytes()),
      ]);
      final first = models.first.id;
      final second = models.last.id;
      expect((await store.list()).length, 2);
      await store.setDefault(second);
      expect(
        (await RecognitionModelStore(fileSystem: files).list()).first.id,
        second,
      );
      await store.delete(second);
      expect((await store.list()).single.id, first);
      await expectLater(store.load(second), throwsStateError);
      await expectLater(store.setDefault(second), throwsStateError);
      await store.delete(first);
      expect(await store.list(), isEmpty);
    },
  );

  test('rechecks older installations even when the checksum matches', () async {
    final bytes = _model('Old')
        .setAsset(kModelWeightsArchiveFile, Uint8List(3))
        .exportAsBytes();
    final id = sha256.convert(bytes).toString();
    await files.updateFile('/$id.bfly', bytes);
    await expectLater(store.load(id), throwsFormatException);
  });

  test('enforces total and declared sizes when reading a model', () {
    final bytes = _model('Large').exportAsBytes();
    final directory = ZipDirectory()..read(InputMemoryStream(bytes));
    // Give the weights the full budget. The manifest and metadata also count.
    final data = ByteData.sublistView(bytes);
    var offset = directory.centralDirectoryOffset;
    for (final header in directory.fileHeaders) {
      if (header.filename == kModelWeightsArchiveFile) {
        data.setUint32(offset + 24, maxArchiveSize, Endian.little);
        break;
      }
      offset +=
          46 +
          header.filename.length +
          (header.extraField?.length ?? 0) +
          header.fileComment.length;
    }
    expect(() => openModelArchive(bytes), throwsFormatException);
    // A falsely small size must not let more bytes through on decompression.
    data.setUint32(offset + 24, 1, Endian.little);
    expect(() => inspectModel(bytes), throwsFormatException);
  });

  test('detects changed bytes on load and repairs on reimport', () async {
    final bytes = _model('Valid').exportAsBytes();
    final model = await store.importModel(bytes);
    await files.updateFile(
      '/${model.id}.bfly',
      _model('Other', character: 'b').exportAsBytes(),
    );
    await expectLater(store.load(model.id), throwsFormatException);
    await store.importModel(bytes);
    expect((await store.load(model.id)).profile.vocabulary, ['', 'a']);
  });

  test(
    'invalid archives and wrong file types never enter local storage',
    () async {
      final valid = _model('Test');
      final link = valid.export()
        ..add(ArchiveFile.symlink(kModelWeightsArchiveFile, 'target'));
      for (final bytes in [
        Uint8List.fromList([1, 2, 3]),
        ZipEncoder().encodeBytes(link),
        valid.setAsset('other', Uint8List(1)).exportAsBytes(),
        _model('Other', format: 'unsupported').exportAsBytes(),
        valid
            .setHandwritingModel(
              valid.getHandwritingModel()!.copyWith(height: 8),
              flattenModel(),
            )
            .exportAsBytes(),
        valid.setAsset(kModelWeightsArchiveFile, Uint8List(3)).exportAsBytes(),
        valid.removeAsset(kModelWeightsArchiveFile).exportAsBytes(),
        valid.removeAsset(kModelManifestArchiveFile).exportAsBytes(),
        valid
            .setMetadata(
              const FileMetadata(type: NoteFileType.pack, name: 'Pack'),
            )
            .exportAsBytes(),
        valid.setAsset(kMetaArchiveFile, Uint8List(65537)).exportAsBytes(),
      ]) {
        await expectLater(store.importModel(bytes), throwsFormatException);
      }
      expect(await files.getKeys(), isEmpty);
    },
  );
}
