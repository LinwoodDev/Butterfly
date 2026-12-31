import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';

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
