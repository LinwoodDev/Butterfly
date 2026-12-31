import 'package:butterfly/api/file_system.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/services.dart';
import 'package:lw_sysapi/lw_sysapi.dart';

const kCustomFontPrefix = 'Custom-';
const kDefaultFontFamily = 'Roboto';
const kBundledFontFamilies = {
  'Comfortaa',
  'Noto Sans Arabic',
  kDefaultFontFamily,
};

String customFontFamily(String name) => '$kCustomFontPrefix$name';

class const AvailableFontFamily({
  required final String name,
  required final bool bundled,
  required final bool system,
}) {}

class FontService(final ButterflyFileSystem _fileSystem) {
  // FontLoader registers families globally. Keep the same face for exports.
  static final _faces = <String, Uint8List>{};

  static Future<Uint8List?> fontData(
    String family, {
    bool italic = false,
  }) async {
    if (!kBundledFontFamilies.contains(family)) return _faces[family];
    final name = family.replaceAll(' ', '') + (italic ? '-Italic' : '');
    return _faces[name] ??= Uint8List.sublistView(
      await rootBundle.load('fonts/$name-Variable.ttf'),
    );
  }

  Future<List<String>>? _systemFonts;
  Future<List<AvailableFontFamily>>? _availableFonts;
  Future<void>? _initialFontLoad;
  final Map<String, Future<void>> _loadedFonts = {};
  final Set<String> _customFonts = {};

  Future<List<String>> getSystemFonts() => _systemFonts ??= _fetchSystemFonts();

  Future<List<AvailableFontFamily>> getFonts() =>
      _availableFonts ??= _listFonts();

  Future<List<AvailableFontFamily>> _listFonts() async {
    await (_initialFontLoad ??= loadFonts());
    final systemFonts = (await getSystemFonts()).toSet();
    final bundledFonts = {...kBundledFontFamilies, ..._customFonts};
    final names = {...systemFonts, ...bundledFonts}.toList()..sort();
    return names
        .map(
          (name) => AvailableFontFamily(
            name: name,
            bundled: bundledFonts.contains(name),
            system: systemFonts.contains(name),
          ),
        )
        .toList();
  }

  Future<void> loadFonts([NoteData? document]) async {
    try {
      final packs = await _fileSystem.getCoreAndUserPacks();
      for (final (_, pack) in packs) {
        await loadFontsFromPack(pack);
      }
      if (document != null) {
        for (final name in document.getBundledPacks()) {
          final pack = document.getBundledPack(name);
          if (pack != null) await loadFontsFromPack(pack);
        }
      }
    } catch (_) {
      // A remote or unavailable pack store must not hide bundled/system fonts.
    }
  }

  Future<void> loadFontsFromPack(NoteData pack) async {
    for (final name in pack.getFonts()) {
      final data = pack.getFont(name);
      if (data != null) await loadFont(name, ByteData.sublistView(data));
    }
  }

  Future<List<String>> _fetchSystemFonts() async {
    try {
      final fonts = await SysAPI.getFonts() ?? const <String>[];
      return fonts.toSet().toList()..sort();
    } catch (_) {
      return const [];
    }
  }

  Future<String?> loadFont(String name, ByteData data) async {
    final dot = name.lastIndexOf('.');
    final baseName = dot > 0 ? name.substring(0, dot) : name;
    final family = baseName.startsWith(kCustomFontPrefix)
        ? baseName
        : customFontFamily(baseName);
    final loading = _loadedFonts.putIfAbsent(family, () async {
      final loader = FontLoader(family)..addFont(Future.value(data));
      await loader.load();
      _faces[family] = Uint8List.sublistView(data);
    });
    try {
      await loading;
      if (_customFonts.add(family)) _availableFonts = null;
      return family;
    } catch (_) {
      _loadedFonts.remove(family);
      return null;
    }
  }
}
