import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:butterfly_api/src/models/pack.dart';

import '../models/archive.dart';
import '../models/data.dart';
import '../models/meta.dart';
import '../models/text.dart' show TextDecorationStyle;

Archive convertTextDataToArchive(Map<String, dynamic> data) {
  data = {...legacyNoteDataJsonMigrator(data)};
  var reader = NoteData(Archive());
  for (final (key, directory) in [
    ('palettes', kPalettesArchiveDirectory),
    ('pages', kPagesArchiveDirectory),
    ('styles', kStylesArchiveDirectory),
    ('components', kComponentsArchiveDirectory),
    ('toolbars', kToolbarsArchiveDirectory),
    ('toolPresets', kToolPresetsArchiveDirectory),
  ]) {
    final entries = data[key] as Map<String, dynamic>?;
    if (entries == null) continue;
    for (final entry in entries.entries) {
      reader = reader.setAsset(
        '$directory/${entry.key}.json',
        utf8.encode(jsonEncode(entry.value)),
      );
    }
  }
  // The text writer uses "packs". Older readers also accepted "pack".
  final packData = data['packs'] is Map ? data['packs'] : data['pack'];
  if (packData is Map<String, dynamic>) {
    for (final pack in packData.entries) {
      reader = reader.setAsset(
        '$kPacksArchiveDirectory/${pack.key}.bfly',
        pack.value is Map<String, dynamic>
            ? NoteData(convertTextDataToArchive(pack.value)).exportAsBytes()
            : base64Decode(pack.value as String),
      );
    }
  }
  final assets =
      (data['assets'] as Map<String, dynamic>?)?.entries ??
      <MapEntry<String, dynamic>>[];
  for (final asset in assets) {
    reader = reader.setAsset(asset.key, base64Decode(asset.value));
  }
  final thumbnail = data['thumbnail'] as String?;
  if (thumbnail?.isNotEmpty == true) {
    final data = UriData.parse(thumbnail!).contentAsBytes();
    reader = reader.setThumbnail(data);
  }
  final info = data['info'] as Map<String, dynamic>?;
  if (info != null) {
    reader = reader.setAsset(kInfoArchiveFile, utf8.encode(jsonEncode(info)));
  }
  reader = reader.setMetadata(
    FileMetadata.fromJson(Map<String, dynamic>.from(data)),
  );
  return reader.export();
}

Map<String, dynamic> convertDocumentToText(NoteData data) {
  final output = <String, dynamic>{};
  void addMap(String name, Map list) {
    if (list.isEmpty) return;
    output[name] = list;
  }

  List<T> sorted<T>(Iterable<T> iterable, [String Function(T)? key]) {
    final func = key ?? (T item) => item.toString();
    final list = iterable.toList();
    list.sort((a, b) => func(a).compareTo(func(b)));
    return list;
  }

  List<T> sortedItem<T extends NamedItem>(Iterable<T> iterable) {
    return sorted(iterable, (item) => item.name);
  }

  output.addAll(data.getMetadata()?.toJson() ?? {});
  final assets = <String, String>{};
  for (final asset in sorted({
    ...data.getValidAssets(),
    for (final font in data.getAssets('$kFontsArchiveDirectory/'))
      '$kFontsArchiveDirectory/$font',
  })) {
    final bytes = data.getAsset(asset);
    if (bytes == null) continue;
    assets[asset] = base64Encode(bytes);
  }
  addMap('assets', assets);

  final packs = <String, String>{};
  for (final pack in sorted(data.getBundledPacks())) {
    final bytes = data.getBundledPackData(pack);
    if (bytes == null) continue;
    packs[pack] = base64Encode(bytes);
  }
  addMap('packs', packs);

  final palettes = <String, Map<String, dynamic>>{};
  for (final palette in sortedItem(data.getNamedPalettes())) {
    palettes[palette.name] = palette.item.toJson();
  }
  addMap('palettes', palettes);

  final styles = <String, Map<String, dynamic>>{};
  for (final style in sortedItem(data.getNamedStyles())) {
    styles[style.name] = style.item.toJson();
  }
  addMap('styles', styles);

  final components = <String, Map<String, dynamic>>{};
  for (final component in sortedItem(data.getNamedComponents())) {
    components[component.name] = component.item.toJson();
  }
  addMap('components', components);

  final toolbars = <String, Map<String, dynamic>>{};
  for (final toolbar in sortedItem(data.getNamedToolbars())) {
    toolbars[toolbar.name] = toolbar.item.toJson();
  }
  addMap('toolbars', toolbars);

  final presets = <String, Map<String, dynamic>>{};
  for (final preset in sortedItem(data.getNamedToolPresets())) {
    presets[preset.name] = preset.item.toJson();
  }
  addMap('toolPresets', presets);

  final pages = <String, Map<String, dynamic>>{};
  for (final name in sorted(data.getPages(true))) {
    final page = data.getPage(name);
    if (page == null) continue;
    pages[name] = page.toJson();
  }
  addMap('pages', pages);

  final thumbnail = data.getThumbnail();
  if (thumbnail != null) {
    output['thumbnail'] = UriData.fromBytes(
      thumbnail,
      mimeType: 'image/png',
    ).toString();
  }

  final info = data.getInfo();
  if (info != null) {
    output['info'] = info.toJson();
  }

  return output;
}

Map<String, dynamic> legacyNoteDataJsonMigrator(Map<String, dynamic> data) {
  // v4 and v5 templates wrapped a document without an outer type or
  // version. v1.3–1.4 also wrote AppDocument.toJson() directly, without
  // a version, when saving a standalone note.
  final template =
      data['document'] is Map &&
      (data['type'] == 'template' || data['type'] == null);
  final source = template ? data['document'] as Map : data;
  // The generated v7 serializers also omitted fileVersion. Distinguish
  // their inline content and pack lists from later page and asset maps.
  final inferredVersion = switch (source) {
    {'type': 'document', 'content': List(), 'painters': List()}
        when !source.containsKey('pages') =>
      7,
    {'type': 'pack', 'components': List(), 'styles': List()} => 7,
    {'content': List(), 'painters': List(), 'handProperty': Map()}
        when source['type'] == null =>
      5,
    _ => template ? 5 : null,
  };
  final rawVersion = source['fileVersion'] ?? data['fileVersion'];
  final version = rawVersion is String
      ? int.parse(rawVersion)
      : rawVersion as int? ?? inferredVersion;
  if (version == null || version < 0 || version >= 8) return data;

  final result = <String, dynamic>{
    ...source,
    'fileVersion': version,
    'type': template ? 'template' : source['type'] ?? 'document',
    if (template) 'directory': data['directory'] ?? data['folder'] ?? '',
  };
  if (version < 7) {
    for (final key in ['createdAt', 'updatedAt']) {
      if (result[key] case String date) {
        result[key] = DateTime.parse(date).millisecondsSinceEpoch;
      }
    }
  }

  final palettes = result['palettes'];
  if (palettes is List) {
    result['palettes'] = _namedAssets(palettes);
  } else if (version < 4 && palettes is Map) {
    result['palettes'] = {
      for (final entry in palettes.entries)
        entry.key as String: {'colors': entry.value},
    };
  }
  if (result['type'] == 'pack') {
    if (result['styles'] case List styles) {
      result['styles'] = _namedAssets(styles);
    }
    if (result['components'] case List components) {
      result['components'] = _namedAssets(components).map(
        (name, component) => MapEntry(name, {
          ...component,
          'elements': _legacyElements(component['elements'], version),
        }),
      );
    }
    return result;
  }

  final packs = result['packs'] is List ? _namedAssets(result['packs']) : null;
  if (packs != null) {
    for (final pack in packs.values) {
      pack['type'] = 'pack';
      pack['fileVersion'] = version;
    }
    result['packs'] = packs;
  }
  if (result['background'] case Map<String, dynamic> background
      when version < 5) {
    result['background'] = {
      'type': 'box',
      for (final MapEntry(:key, :value) in background.entries)
        if (key.isEmpty || key.startsWith('box'))
          key: value
        else
          'box${key[0].toUpperCase()}${key.substring(1)}': value,
    };
  }
  final painters = <Map<String, dynamic>>[
    if (version < 6) ...[
      {'type': 'hand', ...?result['handProperty'] as Map<String, dynamic>?},
      {'type': 'undo'},
      {'type': 'redo'},
    ],
  ];
  for (final item in result['painters'] as List? ?? const []) {
    final tool = Map<String, dynamic>.from(item as Map);
    if (version < 5) {
      if (tool['type'] == 'image') continue;
      if (tool['type'] == 'path-eraser') tool['type'] = 'pathEraser';
      if (tool['type'] == 'pen') tool['property'] = _penProperty(tool);
    }
    if (tool['type'] == 'stamp' && version < 7) {
      // v6 selected a component by its index within the named pack.
      final components = packs?[tool['pack']]?['components'] as List?;
      final index = tool['component'] as int? ?? 0;
      tool['component'] =
          components != null && index >= 0 && index < components.length
          ? {
              'pack': tool['pack'],
              'name': _namedAssets(components).keys.elementAt(index),
            }
          : null;
    }
    painters.add(tool);
  }
  result['painters'] = painters;
  result['content'] = _legacyElements(result['content'], version);
  result['pages'] = {
    '': Map<String, dynamic>.from(result)
      ..remove('packs')
      ..remove('palettes')
      ..remove('thumbnail'),
  };
  return result;
}

// Legacy lists can contain multiple unnamed or identically named entries.
// Each needs its own archive path.
Map<String, Map<String, dynamic>> _namedAssets(List entries) {
  final assets = <String, Map<String, dynamic>>{};
  for (final raw in entries) {
    final item = Map<String, dynamic>.from(raw as Map);
    final name = item['name'] as String? ?? '';
    var key = name;
    for (var index = 2; assets.containsKey(key); index++) {
      key = '$name ($index)';
    }
    assets[key] = item;
  }
  return assets;
}

Map<String, dynamic> _penProperty(Map item) => {
  'strokeWidth': item['strokeWidth'] ?? item['stroke-width'],
  'color': item['color'],
  'fill': item['fill'] ?? false,
};

Map<String, dynamic> convertLegacyLabel(Map label) {
  final property = Map<String, dynamic>.from(label['property'] ?? label);
  if (property['decorationStyle'] case int style) {
    property['decorationStyle'] = TextDecorationStyle.values[style].name;
  }
  return {
    ...label,
    'type': 'text',
    'area': {
      'areaProperty': {'alignment': property['verticalAlignment']},
      'paragraph': {
        'property': {
          'type': 'defined',
          'alignment': property['horizontalAlignment'],
          'span': {...property, 'type': 'defined'},
        },
        'textSpans': [
          {'type': 'text', 'text': label['text']},
        ],
      },
    },
  };
}

List<Map<String, dynamic>> _legacyElements(List? content, int version) {
  final elements = <Map<String, dynamic>>[];
  for (final raw in content ?? const []) {
    final item = Map<String, dynamic>.from(raw as Map);
    final type = item['type'];
    if (version < 5 && (type == 'paint' || type == 'pen')) {
      item['type'] = 'pen';
      item['property'] = _penProperty(item);
    }
    if (version < 6 && (type == 'image' || type == 'svg')) {
      final constraints = item['constraints'];
      final scale = constraints?['scale'] ?? item['scale'];
      if (scale != null &&
          (constraints == null || constraints['type'] == 'scaled')) {
        item['constraints'] = {
          'type': 'scaled',
          'scaleX': scale,
          'scaleY': scale,
        };
      }
    }
    if (version < 7) {
      if (type == 'eraser') continue;
      if (type == 'label') {
        item.addAll(convertLegacyLabel(item));
      } else if (type == 'image') {
        final pixels = item['pixels'];
        final bytes = pixels is String
            ? base64Decode(pixels)
            : List<int>.from(pixels as List);
        item['source'] = UriData.fromBytes(
          bytes,
          mimeType: 'image/png',
        ).toString();
      }
    }
    if (type == 'svg') {
      item['source'] = UriData.fromString(
        (item['data'] ?? item['source']) as String,
        encoding: utf8,
        mimeType: 'image/svg+xml',
      ).toString();
    }
    elements.add(item);
  }
  return elements;
}
