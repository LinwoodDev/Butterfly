import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/services/backup.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Context extends Fake implements BuildContext {}

class _ByteDocumentSystem extends DocumentFileSystem {
  _ByteDocumentSystem(MockFileSystem super.storage)
    : super.raw(
        config: storage.config,
        onDecode: decodeNoteFile,
        onEncode: encodeNoteFile,
        onCreate: (file) => NoteFile(Uint8List.fromList([...file.data, 3])),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'local archive saves keep unique names and can overwrite a note',
    () async {
      final temp = await Directory.systemTemp.createTemp('butterfly_save_');
      addTearDown(() => temp.delete(recursive: true));
      SharedPreferences.setMockInitialValues({'document_path': temp.path});
      final settings = SettingsCubit(await SharedPreferences.getInstance());
      addTearDown(settings.close);
      final service = ButterflyFileSystem(_Context(), settings);
      addTearDown(service.dispose);
      final documents = service.buildDocumentSystem();
      final (note, pdf) = DocumentDefaults.createDocument(name: 'Study')
          .importPdf(Uint8List.fromList([1, 2, 3]));

      final first = await documents.createFileStreamWithName(
        note.exportAsStream(),
        name: 'Study',
        suffix: '.bfly',
      );
      final second = await documents.createFileStreamWithName(
        note.exportAsStream(),
        name: 'Study',
        suffix: '.bfly',
      );
      expect(second.path, isNot(first.path));
      final saved = await documents.saveFileStream(
        first.location,
        note.setName('Edited').exportAsStream(),
      );
      final file = await documents.getAsset(saved.path);
      final bytes = (file! as FileSystemFile<NoteFile>).data!.data;
      final restored = NoteData.fromData(bytes);
      expect(restored.name, 'Edited');
      expect(restored.getAsset(pdf), [1, 2, 3]);
      expect(
        (await Directory(
          '${temp.path}/Documents',
        ).list().toList()).whereType<Directory>(),
        isEmpty,
      );
    },
  );

  test(
    'stream saves preserve the byte backend and typed creation hook',
    () async {
      final storage = MockFileSystem();
      final documents = _ByteDocumentSystem(storage);
      final file = await documents.createFileStreamWithName(
        Stream.fromIterable([
          [1],
          [2],
        ]),
        name: 'Study',
        suffix: '.bfly',
      );
      expect((await storage.readAsset(file.path) as RawFileSystemFile).data, [
        1,
        2,
        3,
      ]);

      await documents.saveFileStream(
        file.location,
        Stream.fromIterable([
          [4],
          [5],
        ]),
      );
      expect((await storage.readAsset(file.path) as RawFileSystemFile).data, [
        4,
        5,
      ]);
    },
  );

  test(
    'local backup stores every data category inside the connection folder',
    () async {
      final temp = await Directory.systemTemp.createTemp('butterfly_backup_');
      addTearDown(() => temp.delete(recursive: true));
      final storage = LocalStorage(paths: {'': '${temp.path}/synced'});
      SharedPreferences.setMockInitialValues({
        'document_path': '${temp.path}/data',
        'connections': [storage.toJson()],
        'backup_remote': storage.identifier,
      });
      final settings = SettingsCubit(await SharedPreferences.getInstance());
      addTearDown(settings.close);
      final service = ButterflyFileSystem(_Context(), settings);
      addTearDown(service.dispose);
      final now = DateTime(2026, 8, 12, 14, 5, 9);
      final backupService = BackupService(service, now: () => now);
      addTearDown(backupService.dispose);
      final note = DocumentDefaults.createDocument(name: 'Test').toFile();
      await service.buildDocumentSystem().createFile('Test.bfly', note);
      final packSystem = service.buildPackSystem();
      final templateSystem = service.buildTemplateSystem();
      await packSystem.createFile('Pens.bfly', DocumentDefaults.createPack());
      await templateSystem.createFile(
        'Daily.bfly',
        DocumentDefaults.createDocument(name: 'Daily').createTemplate(),
      );
      final packBytes = await packSystem.fileSystem.getFile('Pens.bfly');
      final templateBytes = await templateSystem.fileSystem.getFile(
        'Daily.bfly',
      );

      final fileName = await backupService.backupNow();

      expect(fileName, 'Butterfly-2026-08-12_14-05-09.zip');
      final bytes = await File('${storage.getBasePath()}/Backups/$fileName')
          .readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);
      expect(
        {
          for (final entry in archive.files)
            if (entry.isFile)
              entry.name.replaceAll(RegExp('/+'), '/'): entry.content,
        },
        {
          'Documents/Test.bfly': note.data,
          'Packs/Pens.bfly': packBytes,
          'Templates/Daily.bfly': templateBytes,
        },
      );
      expect(settings.state.lastBackup, now.toUtc());
    },
  );

  test(
    'nested backups omit only generated archives in their own folder',
    () async {
      final temp = await Directory.systemTemp.createTemp('butterfly_nested_');
      addTearDown(() => temp.delete(recursive: true));
      final dest = '${temp.path}/Documents/Copy';
      final storage = LocalStorage(name: 'Local', paths: {'': dest});
      SharedPreferences.setMockInitialValues({
        'document_path': temp.path,
        'connections': [storage.toJson()],
        'backup_remote': storage.identifier,
      });
      final settings = SettingsCubit(await SharedPreferences.getInstance());
      addTearDown(settings.close);
      final system = ButterflyFileSystem(_Context(), settings);
      addTearDown(system.dispose);
      var now = DateTime(2026, 8, 12);
      final service = BackupService(system, now: () => now);
      addTearDown(service.dispose);
      final note = DocumentDefaults.createDocument(name: 'Test').toFile();
      await system.buildDocumentSystem().createFile('Notes/Test.bfly', note);
      final first = await service.backupNow();
      await File('$dest/Backups/photos.zip').writeAsBytes([1]);
      await File('${temp.path}/Documents/$first').writeAsBytes([2]);
      now = now.add(const Duration(days: 1));
      final second = await service.backupNow();
      final archive = ZipDecoder().decodeBytes(
        await File('$dest/Backups/$second').readAsBytes(),
      );
      expect(archive.findFile('Documents/Notes/Test.bfly')?.content, note.data);
      expect(archive.findFile('Documents/Copy/Backups/$first'), isNull);
      expect(archive.findFile('Documents/Copy/Backups/photos.zip')?.content, [
        1,
      ]);
      expect(archive.findFile('Documents/$first')?.content, [2]);

      // A standalone data export still includes the whole selected folder.
      final progress = <double>[];
      final bytes = await createButterflyDataArchive(
        system,
        packs: false,
        templates: false,
        onProgress: progress.add,
      );
      final exported = ZipDecoder().decodeBytes(bytes);
      expect(exported.findFile('Notes/Test.bfly')?.content, note.data);
      expect(exported.findFile('Copy/Backups/$first'), isNotNull);
      expect(progress.first, 0);
      expect(progress.last, 1);
    },
  );

  test('empty storage paths disable only their directory types', () async {
    final temp = await Directory.systemTemp.createTemp('butterfly_disabled_');
    addTearDown(() => temp.delete(recursive: true));
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsCubit(await SharedPreferences.getInstance());
    addTearDown(settings.close);
    final service = ButterflyFileSystem(_Context(), settings);
    addTearDown(service.dispose);
    final storage = LocalStorage(
      paths: {
        '': '${temp.path}/storage',
        'documents': '',
        'templates': '',
        'packs': '',
      },
    );
    final documents = service.buildDocumentSystem(storage);
    await documents.initialize(force: true);
    expect(await documents.getAsset('/note.bfly'), isNull);
    await expectLater(
      documents.createFile('/note.bfly', NoteFile(Uint8List(0))),
      throwsStateError,
    );
    await expectLater(documents.createDirectory('/folder'), throwsStateError);
    await expectLater(documents.deleteAsset('/note.bfly'), throwsStateError);
    var listened = false;
    Stream<List<int>> noteStream() async* {
      listened = true;
      yield [1];
    }

    await expectLater(
      documents.createFileStreamWithName(noteStream(), name: 'note'),
      throwsStateError,
    );
    expect(listened, isFalse);
    for (final system in [
      service.buildTemplateSystem(storage),
      service.buildPackSystem(storage),
    ]) {
      await system.initialize(force: true);
      expect(await system.getFiles(), isEmpty);
      await expectLater(
        Future.sync(() => system.updateFile('note', NoteData(Archive()))),
        throwsStateError,
      );
    }
    expect(await Directory(storage.getBasePath()).exists(), isFalse);
    final enabled = storage.copyWith(
      paths: {...storage.paths, 'templates': '.'},
    );
    await service.buildTemplateSystem(enabled).initialize();
    expect(await Directory(storage.getBasePath()).exists(), isTrue);
    expect(
      await Directory('${storage.getBasePath()}/Documents').exists(),
      isFalse,
    );
    expect(await Directory('${storage.getBasePath()}/Packs').exists(), isFalse);
  });
}
