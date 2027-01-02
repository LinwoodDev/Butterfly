import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const old = 'school/Original.bfly';
  const location = FavoriteLocation(remote: '', path: old);
  late SettingsCubit settings;
  late TemplateFileSystem system;
  late bool rejectWrite;
  setUp(() async {
    SharedPreferences.setMockInitialValues({'default_template': old});
    settings = SettingsCubit(await SharedPreferences.getInstance());
    addTearDown(settings.close);
    await settings.toggleFavoriteTemplate(location);
    rejectWrite = false;
    system = MockTypedKeyFileSystem<NoteData>(
      onEncode: (data) {
        if (rejectWrite) throw StateError('Write failed');
        return encodeNoteData(data);
      },
      onDecode: decodeNoteData,
    );
    await system.initialize();
    await system.updateFile(
      old,
      DocumentDefaults.createDocument().createTemplate(name: 'Original'),
    );
  });

  test('failed template rename keeps the source and references', () async {
    rejectWrite = true;
    await expectLater(
      renameTemplate(system, settings, location, 'New'),
      throwsStateError,
    );
    expect((await system.getFile(old))!.name, 'Original');
    expect(settings.state.defaultTemplate, old);
    expect(settings.state.favoriteTemplates, [location]);
  });

  test(
    'template rename preserves folder and follows the actual available name',
    () async {
      const taken = 'school/Exam_ part 2.bfly';
      await system.updateFile(
        taken,
        DocumentDefaults.createDocument().createTemplate(name: 'Existing'),
      );
      await renameTemplate(system, settings, location, 'Exam: part 2');
      const target = 'school/Exam_ part 2 (1).bfly';
      expect((await system.getFile(taken))!.name, 'Existing');
      expect((await system.getFile(target))!.name, 'Exam: part 2');
      expect(await system.getFile(old), isNull);
      expect(settings.state.defaultTemplate, target);
      expect(settings.state.favoriteTemplates, [
        location.copyWith(path: target),
      ]);
    },
  );
}
