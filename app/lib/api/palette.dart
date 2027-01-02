import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:dart_leap/dart_leap.dart';
import 'package:lw_file_system/lw_file_system.dart';

typedef PaletteEdit = ColorPalette? Function(ColorPalette current);

PaletteEdit pinPaletteColor(SRGBColor color) =>
    (current) => current.copyWith(colors: [...current.colors, color]);

/// A stale index must never replace or delete a different color.
PaletteEdit changePaletteColor(
  int index,
  SRGBColor expected,
  SRGBColor? value,
) => (current) {
  if (current.colors.elementAtOrNull(index) != expected) return null;
  final colors = current.colors.toList();
  if (value == null) {
    colors.removeAt(index);
  } else {
    colors[index] = value;
  }
  return current.copyWith(colors: colors);
};

/// Keep reads and edits on the same connection even if the default changes.
class PaletteStore {
  final ButterflyFileSystem _fileSystem;
  final ExternalStorage? storage;
  final String _connection;
  final String _devicePath;

  PaletteStore(this._fileSystem, ButterflySettings settings)
    : storage = settings.getDefaultRemote(),
      _connection = settings.defaultRemote,
      _devicePath = settings.documentPath;

  bool get _available {
    final settings = _fileSystem.settingsCubit.state;
    final original = storage;
    if (original == null) {
      return _connection.isEmpty && settings.documentPath == _devicePath;
    }
    final current = settings.getRemote(_connection);
    if (current == null || current.paths['packs'] != original.paths['packs']) {
      return false;
    }
    if (original is RemoteStorage) {
      return current is RemoteStorage &&
          current.connectionKey == original.connectionKey &&
          current.isConnectionEncryptionEnabled ==
              original.isConnectionEncryptionEnabled;
    }
    return current is LocalStorage &&
        current.getFullPath('packs') == original.getFullPath('packs') &&
        (current.getFullPath('packs').isNotEmpty ||
            settings.documentPath == _devicePath);
  }

  Future<PackItem<ColorPalette>?> load([PackAssetLocation? location]) async {
    if (!_available) return null;
    if (location == null) return _fileSystem.findDefaultPalette(storage);
    final packs = await _fileSystem.getCoreAndUserPacks(storage);
    for (final (namespace, pack) in packs) {
      if (namespace != location.namespace) continue;
      final palette = pack.getPalette(location.key);
      if (palette != null) return PackItem(location, pack, palette);
    }
    for (final (namespace, pack) in packs) {
      final palette = pack.getNamedPalettes().firstOrNull;
      if (palette != null) return palette.toPack(pack, namespace);
    }
    return null;
  }

  Future<PackItem<ColorPalette>?> save(
    PackItem<ColorPalette> selected,
    PaletteEdit edit,
  ) async {
    if (!_available) return null;
    final pack = await _fileSystem.updatePack(selected.location, (current) {
      if (!_available) return null;
      final previous = current.getPalette(selected.key);
      if (previous == null) return null;
      final palette = edit(previous);
      return palette == null ? null : current.setPalette(selected.key, palette);
    }, system: _fileSystem.buildPackSystem(storage));
    if (pack == null) return null;
    return PackItem(selected.location, pack, pack.getPalette(selected.key)!);
  }
}
