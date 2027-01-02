import 'dart:io';
import 'dart:typed_data';

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/api/palette.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:dart_leap/dart_leap.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Context extends Fake implements BuildContext {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('saving never restores a deleted custom palette or pack', () async {
    final temp = await Directory.systemTemp.createTemp('butterfly_palette_');
    addTearDown(() => temp.delete(recursive: true));
    SharedPreferences.setMockInitialValues({'document_path': temp.path});
    final settings = SettingsCubit(await SharedPreferences.getInstance());
    addTearDown(settings.close);
    final service = ButterflyFileSystem(_Context(), settings);
    addTearDown(service.dispose);
    final system = service.buildDefaultPackSystem();
    final store = PaletteStore(service, settings.state);
    final inherited = (await store.load())!;
    final pin = pinPaletteColor(const SRGBColor(0xFF123456));
    final saved = await store.save(inherited, pin);
    expect(saved!.item.colors, [
      ...inherited.item.colors,
      const SRGBColor(0xFF123456),
    ]);

    final path = '$kPalettesArchiveDirectory/${inherited.key}.json';
    final broken = Uint8List.fromList([0xff]);
    final core = (await system.getFile(kCorePackFileName))!;
    await system.updateFile(kCorePackFileName, core.setAsset(path, broken));
    expect(await store.save(inherited, pin), isNull);
    expect((await system.getFile(kCorePackFileName))!.getAsset(path), broken);

    const location = PackAssetLocation('Custom.bfly', 'Swatches');
    final empty = DocumentDefaults.createPack();
    await system.createFile(
      location.namespace,
      empty.setPalette(location.key, inherited.item),
    );
    final selected = (await store.load(location))!;
    await system.updateFile(location.namespace, empty);
    expect(await store.save(selected, pin), isNull);
    expect(
      (await system.getFile(location.namespace))!.getPalette(location.key),
      isNull,
    );
    await system.deleteFile(location.namespace);
    expect(await store.save(selected, pin), isNull);
    expect(await system.getFile(location.namespace), isNull);
  });

  for (final onDevice in [false, true]) {
    test(
      'pinning colors preserves separate Core packs (device default: $onDevice)',
      () async {
        final temp = await Directory.systemTemp.createTemp(
          'butterfly_palette_',
        );
        addTearDown(() => temp.delete(recursive: true));
        final storage = LocalStorage(
          name: 'Notes',
          paths: {'': '${temp.path}/notes'},
        );
        SharedPreferences.setMockInitialValues({
          'document_path': '${temp.path}/data',
          'connections': [storage.toJson()],
          'default_remote': onDevice ? '' : storage.identifier,
        });
        final settings = SettingsCubit(await SharedPreferences.getInstance());
        addTearDown(settings.close);
        final service = ButterflyFileSystem(_Context(), settings);
        addTearDown(service.dispose);
        final source = service.buildPackSystem(onDevice ? null : storage);
        final other = service.buildPackSystem(onDevice ? storage : null);
        await source.initialize();
        await other.initialize();
        final preset = PenTool();
        await source.createFile(
          kCorePackFileName,
          DocumentDefaults.createPack().setToolPreset('mine', preset),
        );
        await other.createFile(
          kCorePackFileName,
          DocumentDefaults.createPack().setToolPreset('other', EraserTool()),
        );
        final otherBytes = await other.fileSystem.getFile(kCorePackFileName);

        final store = PaletteStore(service, settings.state);
        final selected = (await store.load())!;
        expect(selected.pack.getToolPreset('mine'), preset);
        // Another editor pinned a color and saved a preset after loading.
        const otherColor = SRGBColor(0xFFABCDEF);
        final interim = selected.item.copyWith(
          colors: [...selected.item.colors, otherColor],
        );
        final changed = (await source.getFile(kCorePackFileName))!
            .setPalette(selected.key, interim)
            .setToolPreset('later', EraserTool(strokeWidth: 42));
        await source.updateFile(kCorePackFileName, changed);
        await settings.setDefaultRemote(onDevice ? storage.identifier : '');
        await store.save(
          selected,
          pinPaletteColor(const SRGBColor(0xFF123456)),
        );
        final reloaded = (await store.load(selected.location))!;
        expect(reloaded.item.colors, [
          ...interim.colors,
          const SRGBColor(0xFF123456),
        ]);
        expect(reloaded.pack.getToolPreset('mine'), preset);
        expect(
          reloaded.pack.getToolPreset('later'),
          EraserTool(strokeWidth: 42),
        );
        final deleted = await store.save(
          selected,
          changePaletteColor(0, selected.item.colors.first, null),
        );
        expect(deleted!.item.colors, reloaded.item.colors.skip(1));
        final conflict = await store.save(
          selected,
          changePaletteColor(0, selected.item.colors.first, null),
        );
        expect(conflict, isNull);
        expect((await store.load(selected.location))!.item, deleted.item);
        expect(await other.fileSystem.getFile(kCorePackFileName), otherBytes);

        if (!onDevice) {
          final beforeRemoval = await source.fileSystem.getFile(
            kCorePackFileName,
          );
          await settings.deleteRemote(storage.identifier);
          expect(
            await store.save(deleted, pinPaletteColor(otherColor)),
            isNull,
          );
          expect(await store.load(selected.location), isNull);
          expect(
            await source.fileSystem.getFile(kCorePackFileName),
            beforeRemoval,
          );
          expect(await other.fileSystem.getFile(kCorePackFileName), otherBytes);
        }
      },
    );
  }
}
