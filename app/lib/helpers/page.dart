import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';

String reserveUniqueName(Set<String> names, String base) {
  var name = base, suffix = 1;
  while (!names.add(name)) {
    name = '$base (${suffix++})';
  }
  return name;
}

extension ImportedPresets on DocumentInfo {
  DocumentInfo withImportedPresets(
    List<ExportPreset> presets,
    Map<String, String> pageIds,
  ) => presets.isEmpty
      ? this
      : copyWith(
          exportPresets: [
            ...exportPresets,
            ...resolveImportedPresets(presets, pageIds),
          ],
        );

  Iterable<ExportPreset> resolveImportedPresets(
    List<ExportPreset> presets,
    Map<String, String> pageIds,
  ) sync* {
    final names = exportPresets.map((e) => e.name).toSet();
    for (final preset in presets) {
      yield preset.copyWith(
        name: reserveUniqueName(names, preset.name),
        areas: [
          for (final area in preset.areas)
            area.copyWith(page: pageIds[area.page] ?? area.page),
        ],
      );
    }
  }
}

extension DocumentPageHelper on DocumentPage {
  /// New layers are materialized by mapLayer on the first edit.
  String drawingLayer(Set<String> invisibleLayers, {String? preferred}) {
    String? top;
    for (final layer in layers.reversed) {
      final id = layer.id;
      if (id == null || id.isEmpty || invisibleLayers.contains(id)) continue;
      if (id == preferred) return id;
      top ??= id;
    }
    return top ?? createUniqueId();
  }

  String? createAreaName(BuildContext context, [bool askForName = false]) {
    var count = areas.length + 1;
    var name = '';
    while (name.isEmpty || getAreaByName(name) != null) {
      name = AppLocalizations.of(context).areaIndex(count);
      count++;
    }
    return name;
  }
}
