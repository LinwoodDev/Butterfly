import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:dart_leap/dart_leap.dart';

import '../../butterfly_api.dart';

const kArchiveSignature = 0x50;

NoteData noteDataMigrator(Uint8List data, {String? password}) {
  Archive archive;
  if (data.isNotEmpty && data[0] != kArchiveSignature) {
    final map = json.decode(utf8.decode(data)) as Map<String, dynamic>;
    archive = convertTextDataToArchive(map);
  } else {
    archive = ZipDecoder().decodeBytes(data, password: password);
  }
  return archiveNoteDataMigrator(archive, password: password);
}

NoteData archiveNoteDataMigrator(Archive archive, {String? password}) {
  var noteData = NoteData.build(archive, password: password);
  var metadata = noteData.getMetadata();
  if (metadata != null) {
    final fileVersion = metadata.fileVersion ?? kFileVersion;
    // Previous releases could mark a partially migrated archive as v13.
    // Repair those entries without changing the format or its metadata.
    if (fileVersion < kFileVersion || fileVersion == 13) {
      noteData = _migrate(noteData, metadata);
    }
    metadata = noteData.getMetadata();
    if (metadata != null && (metadata.fileVersion ?? 0) < kFileVersion) {
      noteData = noteData.setMetadata(
        metadata.copyWith(fileVersion: kFileVersion),
      );
    }
  }
  return noteData;
}

NoteData _migrate(NoteData noteData, FileMetadata metadata) {
  final version = metadata.fileVersion ?? kFileVersion;
  Iterable<String> jsonFiles(String directory) =>
      noteData.getAssets('$directory/').where((path) => path.endsWith('.json'));

  if (version < 9) {
    var pagePath = '$kPagesArchiveDirectory/default.json';
    if (noteData.getAsset(pagePath) == null) {
      final pages = jsonFiles(kPagesArchiveDirectory).toList();
      if (pages.isNotEmpty) {
        pagePath = '$kPagesArchiveDirectory/${pages.first}';
      }
    }
    final page = noteData.getAsset(pagePath);
    if (page != null) {
      final pageData = json.decode(utf8.decode(page)) as Map<String, dynamic>;
      noteData = noteData.setAsset(
        kInfoArchiveFile,
        utf8.encode(
          json.encode({
            ...pageData,
            'painters': (pageData['painters'] as List? ?? [])
                .where((element) => element['type'] != 'waypoint')
                .toList(),
          }),
        ),
      );
    }
  }
  if (version < 10) {
    for (final page in jsonFiles(kPagesArchiveDirectory)) {
      final data = noteData.getAsset('$kPagesArchiveDirectory/$page');
      if (data == null) continue;
      final pageData = json.decode(utf8.decode(data)) as Map<String, dynamic>;
      final backgroundType = pageData['background']?['type'];
      if (backgroundType == 'box') {
        pageData['background'] = {
          'type': 'texture',
          'texture': {...pageData['background'], 'type': 'pattern'},
        };
      }
      pageData['backgrounds'] = [
        if (backgroundType != null && backgroundType != 'empty')
          pageData['background'],
      ];
      noteData = noteData.setAsset(
        '$kPagesArchiveDirectory/$page',
        utf8.encode(json.encode(pageData)),
      );
    }
    final info = noteData.getAsset(kInfoArchiveFile);
    if (info != null) {
      final infoData = json.decode(utf8.decode(info)) as Map<String, dynamic>;
      infoData['view'] = infoData['tool'];
      infoData['tools'] = (infoData['painters'] as List? ?? []).map((e) {
        if (e['type'] == 'hand') {
          e['type'] = 'select';
        } else if (e['type'] == 'move') {
          e['type'] = 'hand';
        }
        return e;
      }).toList();
      noteData = noteData.setAsset(
        kInfoArchiveFile,
        utf8.encode(json.encode(infoData)),
      );
    }
  }
  if (version < 11) {
    for (final page in jsonFiles(kPagesArchiveDirectory)) {
      final data = noteData.getAsset('$kPagesArchiveDirectory/$page');
      if (data == null) continue;
      final pageData = json.decode(utf8.decode(data)) as Map<String, dynamic>;
      final content = pageData['content'] as List?;
      final newLayer = {
        'id': createUniqueId(),
        'content':
            content?.map((e) => {...e, 'collection': e['layer']}).toList() ??
            [],
      };
      pageData['layers'] = [newLayer];
      noteData = noteData.setAsset(
        '$kPagesArchiveDirectory/$page',
        utf8.encode(json.encode(pageData)),
      );
    }
    final info = noteData.getAsset(kInfoArchiveFile);
    if (info != null) {
      final infoData = json.decode(utf8.decode(info)) as Map<String, dynamic>;
      infoData['tools'] = (infoData['tools'] as List? ?? []).map((e) {
        if (e['type'] == 'layer') {
          e['type'] = 'collection';
        }
        return e;
      }).toList();
      noteData = noteData.setAsset(
        kInfoArchiveFile,
        utf8.encode(json.encode(infoData)),
      );
    }
  }
  // Some v12 and v13 archives still contain pre-v12 references and spans
  // on pages that were never edited. Repair these alongside paint migration.
  if (version <= 13) {
    final repair = _EntryMigration(noteData, version);
    // Keep already migrated v13 entries byte-for-byte, including fields
    // that the current models do not recognize.
    void migrateJson(String path, void Function(Map<String, dynamic>) update) {
      final data = noteData.getAsset(path);
      if (data == null) return;
      // A v13 repair is optional. Leave malformed entries untouched so
      // getPage/getInfo report the specific error when the entry is read.
      final Map<String, dynamic> json;
      try {
        json = jsonDecode(utf8.decode(data)) as Map<String, dynamic>;
        repair.changed = version < 13;
        update(json);
      } on FormatException {
        if (version < 13) rethrow;
        return;
      } on TypeError {
        if (version < 13) rethrow;
        return;
      }
      if (repair.changed) {
        noteData = noteData.setAsset(path, utf8.encode(jsonEncode(json)));
      }
    }

    // Current archives may contain hundreds of untouched pages. Repair
    // them on access, before either the editor or preview decodes the page.
    if (version < 13) {
      for (final page in jsonFiles(kPagesArchiveDirectory)) {
        migrateJson('$kPagesArchiveDirectory/$page', repair.updatePage);
      }
    }
    migrateJson(kInfoArchiveFile, (data) => repair.updateItems(data['tools']));
    for (final component in jsonFiles(kComponentsArchiveDirectory)) {
      migrateJson(
        '$kComponentsArchiveDirectory/$component',
        (data) => repair.updateItems(data['elements']),
      );
    }
    for (final preset in jsonFiles(kToolPresetsArchiveDirectory)) {
      migrateJson('$kToolPresetsArchiveDirectory/$preset', repair.updateItem);
    }
    for (final toolbar in jsonFiles(kToolbarsArchiveDirectory)) {
      migrateJson(
        '$kToolbarsArchiveDirectory/$toolbar',
        (data) => repair.updateItems(data['tools']),
      );
    }
  }
  return noteData;
}

bool repairLegacyPage(NoteData note, Map<String, dynamic> page) {
  final migration = _EntryMigration(note, 13);
  migration.updatePage(page);
  return migration.changed;
}

class _EntryMigration {
  final NoteData noteData;
  final int version;
  _EntryMigration(this.noteData, this.version);

  final packs = <String, NoteData?>{};
  var changed = false;
  void resolvePackAsset(Map item, String key, String kind) {
    final location = item[key];
    if (location is! Map ||
        location.containsKey('item') ||
        !location.containsKey('pack')) {
      return;
    }
    final pack = location['pack'] as String?;
    final name = location['name'] as String?;
    changed = true;
    item[key] = null;
    if (pack == null || pack.isEmpty || name == null || name.isEmpty) return;
    final data = packs.putIfAbsent(pack, () => noteData.getBundledPack(pack));
    final asset = data?.getAsset('$kind/$name.json');
    if (asset == null) return;
    item[key] = {'name': name, 'item': jsonDecode(utf8.decode(asset))};
  }

  Map<String, dynamic> solidPaint(dynamic color, [int fallback = 0xFF000000]) {
    final value = color is int ? color : fallback;
    return {'type': 'solid', 'color': value};
  }

  void migratePaint(Map data, String source, String target, int fallback) {
    if (data[target] != null) return;
    // Older migrations skipped stamp elements and presets. On current
    // documents only repair entries that still carry a legacy color.
    if (version >= 13 && data[source] is! int) return;
    data[target] = solidPaint(data[source], fallback);
    changed = true;
  }

  void updateShapeFill(Map? shape) {
    if (shape == null) return;
    if (!const ['circle', 'rectangle', 'triangle'].contains(shape['type'])) {
      return;
    }
    migratePaint(shape, 'fillColor', 'fillPaint', 0x00000000);
  }

  void updateProperty(
    Map? property, {
    bool hasFill = false,
    bool hasShape = false,
  }) {
    if (property == null) return;
    if (version < 12 && hasFill && property['fill'] is bool) {
      final filled = property['fill'] == true;
      property['fill'] = filled
          ? property['color'] ?? SRGBColor.black.value
          : SRGBColor.transparent.value;
      if (filled) property['color'] = SRGBColor.transparent.value;
    }
    // The old v12 migrator wrote null for the outline of filled strokes.
    final noOutline =
        hasFill &&
        property.containsKey('color') &&
        property['color'] == null &&
        property['fill'] is int;
    // A v13 page migrated but never edited still has both legacy fields
    // and the black fallback generated from the null outline.
    if (noOutline &&
        (property['paint'] == null ||
            (property['paint']?['type'] == 'solid' &&
                property['paint']?['color'] == SRGBColor.black.value))) {
      changed = true;
      property['paint'] = solidPaint(SRGBColor.transparent.value);
    }
    migratePaint(property, 'color', 'paint', 0xFF000000);
    if (hasFill) {
      migratePaint(property, 'fill', 'fillPaint', 0x00000000);
    }
    if (hasShape) {
      updateShapeFill(property['shape'] as Map?);
    }
  }

  void updateItem(Map? item) {
    if (item == null) return;
    // Earlier v6 conversions placed the entire original label inside
    // the paragraph property instead of building a text area.
    if (item['type'] == 'text' && item['area'] == null) {
      final label = item['property']?['paragraph']?['span'];
      if (label is Map && label['type'] == 'label') {
        item.addAll(convertLegacyLabel(label));
        item['collection'] ??= label['layer'];
        changed = true;
      }
    }
    switch (item['type']) {
      case 'text':
      case 'markdown':
      case 'label':
        resolvePackAsset(item, 'styleSheet', kStylesArchiveDirectory);
        for (final span
            in item['area']?['paragraph']?['textSpans'] ?? const []) {
          if (span['type'] != null) continue;
          changed = true;
          span['type'] = 'text';
        }
      case 'stamp':
        resolvePackAsset(item, 'component', kComponentsArchiveDirectory);
        updateItems(item['component']?['item']?['elements']);
      case 'pathEraser':
        changed = true;
        item['type'] = 'eraser';
        item['mode'] = 'path';
      case 'pen':
      case 'polygon':
        updateProperty(item['property'] as Map?, hasFill: true);
      case 'shape':
        updateProperty(item['property'] as Map?, hasShape: true);
    }
  }

  void updateItems(dynamic items) {
    for (final item in items as List? ?? const []) {
      updateItem(item as Map?);
    }
  }

  void updatePage(Map<String, dynamic> data) {
    for (final layer in data['layers'] as List? ?? const []) {
      updateItems(layer?['content']);
    }
  }
}
