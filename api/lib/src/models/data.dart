import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lw_file_system_api/archive.dart';
import 'package:lw_handwriting/lw_handwriting.dart' show HandwritingModel;

import '../../butterfly_text.dart';
import '../converter/note.dart';
import '../converter/text.dart';
import 'archive.dart';
import 'info.dart';
import 'meta.dart';
import 'pack.dart';
import 'page.dart';
import 'tool.dart';

final Set<String> validAssetPaths = {
  kImagesArchiveDirectory,
  kTexturesArchiveDirectory,
  kPdfArchiveDirectory,
};

String getAssetFileName(String fileExtension, Uint8List data) {
  final hash = sha512256.convert(data);
  final name = hash.toString();
  return '$name.$fileExtension';
}

class _ZipChunks implements Sink<List<int>> {
  final bytes = BytesBuilder(copy: false);

  @override
  void add(List<int> data) => bytes.add(data);

  @override
  void close() {}
}

final class NoteFile(final Uint8List data) {
  bool isEncrypted() => isZipEncrypted(data);

  (String?, NoteData)? _data;
  (String?, NoteDisplay)? _display;

  NoteData? load({String? password}) {
    if (_data != null && _data?.$1 == password) {
      return _data?.$2;
    }
    try {
      final data = NoteData.fromData(this.data, password: password);
      _data = (password, data);
      return data;
    } catch (_) {
      return null;
    }
  }

  NoteDisplay? display({String? password}) {
    if (_display != null && _display?.$1 == password) {
      return _display?.$2;
    }
    if (_data != null && _data?.$1 == password) {
      return _data?.$2;
    }
    try {
      final display = SimpleNoteDisplay.fromData(data, password: password);
      _display = (password, display);
      return display;
    } catch (_) {
      return null;
    }
  }
}

abstract class NoteDisplay<T> extends ArchiveData<T> {
  NoteDisplay(super.archive, {super.state});
  NoteDisplay.build(super.archive, {super.password}) : super.build();

  NoteFileType? get type => getMetadata()?.type;

  String? get name => getMetadata()?.name;

  bool get isValid => getMetadata() != null;

  /// Reads the recognition profile without loading the model weights.
  @useResult
  HandwritingModel? getHandwritingModel() {
    if (type != NoteFileType.model) return null;
    try {
      final bytes = getAsset(kModelManifestArchiveFile);
      if (bytes == null) return null;
      return HandwritingModel.fromJson(
        jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Uint8List? _thumbnail;
  bool _thumbnailLoaded = false;

  @useResult
  Uint8List? getThumbnail() {
    if (_thumbnailLoaded) return _thumbnail;
    try {
      _thumbnail = getAsset(kThumbnailArchiveFile);
      _thumbnailLoaded = true;
      return _thumbnail;
    } catch (_) {
      _thumbnailLoaded = true;
      return null;
    }
  }

  FileMetadata? _metadata;
  bool _metadataLoaded = false;

  @useResult
  FileMetadata? getMetadata() {
    if (_metadataLoaded) return _metadata;
    try {
      final data = getAsset(kMetaArchiveFile);
      if (data == null) {
        _metadataLoaded = true;
        return null;
      }
      final content = utf8.decode(data);
      if (content.isEmpty) {
        _metadataLoaded = true;
        return null;
      }
      final json = jsonDecode(content) as Map<String, dynamic>;
      _metadata = FileMetadata.fromJson(json);
      _metadataLoaded = true;
      return _metadata;
    } catch (_) {
      _metadataLoaded = true;
      return null;
    }
  }
}

class SimpleNoteDisplay extends NoteDisplay<SimpleNoteDisplay> {
  SimpleNoteDisplay(super.archive, {super.state});
  SimpleNoteDisplay.build(super.archive, {super.password}) : super.build();

  factory SimpleNoteDisplay.fromData(Uint8List data, {String? password}) {
    final archive = data.isNotEmpty && data[0] != kArchiveSignature
        ? convertTextDataToArchive(
            json.decode(utf8.decode(data)) as Map<String, dynamic>,
          )
        : ZipDecoder().decodeBytes(data, password: password);
    return SimpleNoteDisplay.build(archive, password: password);
  }

  @override
  @useResult
  SimpleNoteDisplay updateState(ArchiveState state) =>
      SimpleNoteDisplay(archive, state: state);
}

final class NoteData extends NoteDisplay<NoteData> {
  final NoteData? parent;

  NoteData(super.archive, {super.state, this.parent});
  NoteData.build(super.archive, {super.password, this.parent}) : super.build();

  factory NoteData.fromData(Uint8List data, {String? password}) {
    return noteDataMigrator(data, password: password);
  }

  factory NoteData.fromArchive(Archive archive, {String? password}) {
    return archiveNoteDataMigrator(archive, password: password);
  }

  factory NoteData.fromJson(dynamic json, {String? password}) =>
      NoteData.fromData(base64Decode(json as String), password: password);

  @override
  Uint8List exportAsBytes() {
    if (isEncrypted) return super.exportAsBytes();
    final archive = _exportArchive();
    return ZipEncoder().encodeBytes(
      archive,
      output: archive.any((file) => file.compression == CompressionType.none)
          ? OutputMemoryStream(size: _zipCapacity(archive))
          : null,
      autoClose: true,
    );
  }

  Stream<Uint8List> exportAsStream() async* {
    // Batch ZIP pieces to avoid a write for every encoder step.
    const writeSize = 1024 * 1024;
    final archive = _exportArchive();
    final chunks = _ZipChunks();
    final output = SinkOutputStream(chunks);
    final encoder = ZipEncoder(password: password, streamed: true)
      ..startEncode(output, level: DeflateLevel.bestSpeed);
    for (final file in archive) {
      final body = encoder.addHeader(file);
      if (body != null) {
        while (body.step()) {
          if (chunks.bytes.length >= writeSize) yield chunks.bytes.takeBytes();
        }
        body.finish();
      }
      if (chunks.bytes.length >= writeSize) yield chunks.bytes.takeBytes();
    }
    encoder.endEncode(comment: archive.comment);
    output.flush();
    if (chunks.bytes.isNotEmpty) yield chunks.bytes.takeBytes();
  }

  Archive _exportArchive() {
    final archive = export();
    if (isEncrypted) return archive;
    final pdfs = archive.where(
      (file) => file.isFile && file.name.startsWith('$kPdfArchiveDirectory/'),
    );
    // PDFs usually compress their own streams. Store them directly to avoid
    // buffering a second copy during deflate.
    for (final pdf in pdfs) {
      pdf.compression = CompressionType.none;
    }
    return archive;
  }

  // Include metadata in the estimate so writing it after a large PDF does
  // not double the output buffer.
  static int _zipCapacity(Archive archive) {
    const endOfCentralDirectorySize = 22;
    const entryHeaderAllowance = 160;
    return archive.fold(endOfCentralDirectorySize, (size, file) {
      final headers = entryHeaderAllowance + 6 * file.name.length;
      final deflateOverhead = file.compression == CompressionType.none
          ? 0
          : (file.size >> 6) + 64;
      return size + headers + file.size + deflateOverhead;
    });
  }

  NoteData setName(String? value) {
    final meta = getMetadata();
    if (meta == null || value == null) return this;
    return setMetadata(meta.copyWith(name: value));
  }

  @override
  @useResult
  NoteData updateState(ArchiveState state) =>
      NoteData(archive, state: state, parent: parent);

  @useResult
  (NoteData, String) importAsset(
    String path,
    Uint8List data,
    String fileExtension,
  ) {
    final newPath = '$path/${getAssetFileName(fileExtension, data)}';
    if (getAsset(newPath) != null) {
      return (this, newPath);
    }
    return (setAsset(newPath, data), newPath);
  }

  bool containsAsset(String path, Uint8List data, String fileExtension) {
    final assetPath = getAssetFileName(fileExtension, data);
    return getAssets(path).contains(assetPath);
  }

  String _getFileName(String name, String fileExtension) =>
      '$name${fileExtension.isNotEmpty ? '.$fileExtension' : ''}';

  String findUniqueName(String path, String fileExtension, [String name = '']) {
    final assets = getAssets('$path/');
    if (!assets.contains(_getFileName(name, fileExtension)) &&
        name.trim().isNotEmpty) {
      return _getFileName(name, fileExtension);
    }
    var i = 1;
    String getName() => _getFileName('$name ($i)', fileExtension).trim();
    while (assets.contains(getName())) {
      i++;
    }
    return getName();
  }

  @useResult
  NoteData setThumbnail(Uint8List data) =>
      setAsset(kThumbnailArchiveFile, data);

  @useResult
  NoteData setMetadata(FileMetadata metadata) =>
      setAsset(kMetaArchiveFile, utf8.encode(jsonEncode(metadata.toJson())));

  // Model specific

  @useResult
  Uint8List? getModelWeights() {
    if (type != NoteFileType.model) return null;
    final bytes = getAsset(kModelWeightsArchiveFile);
    return bytes == null || bytes.isEmpty ? null : bytes;
  }

  @useResult
  NoteData setHandwritingModel(HandwritingModel model, Uint8List weights) {
    if (type != NoteFileType.model) {
      throw StateError('Expected a Butterfly model file');
    }
    model.validate();
    if (weights.isEmpty) throw ArgumentError('Empty model weights');
    return setAsset(
      kModelManifestArchiveFile,
      utf8.encode(jsonEncode(model.toJson())),
    ).setAsset(kModelWeightsArchiveFile, weights);
  }

  // Document specific

  @useResult
  NoteData createTemplate({
    String? name,
    String? description,
    String? directory,
    String? fileName,
    Uint8List? thumbnail,
  }) {
    // Copy archive
    final archive = export();
    var template = NoteData(archive);
    // Change metadata
    final metadata = getMetadata();
    final newMetadata = FileMetadata(
      type: NoteFileType.template,
      name: name ?? metadata?.name ?? '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      description: description ?? metadata?.description ?? '',
      fileVersion: kFileVersion,
      directory: directory ?? metadata?.directory ?? '',
      fileName: fileName ?? metadata?.fileName ?? '',
    );
    template = template.setMetadata(newMetadata);
    if (thumbnail != null) template = template.setThumbnail(thumbnail);
    return NoteData(template.export());
  }

  @useResult
  NoteData createDocument({
    String name = '',
    DateTime? createdAt,
    bool disablePages = false,
  }) {
    final archive = export();
    var document = NoteData(archive);
    final metadata = getMetadata();
    createdAt ??= DateTime.now().toUtc();
    final newMetadata = FileMetadata(
      type: NoteFileType.document,
      name: name,
      createdAt: createdAt,
      updatedAt: createdAt,
      description: metadata?.description ?? '',
      fileVersion: kFileVersion,
      directory: metadata?.directory ?? '',
    );
    document = document.setMetadata(newMetadata);
    if (disablePages) {
      for (final page in document.getPages(true)) {
        document = document.removePage(page);
      }
    }
    return document;
  }

  static String getPageNameFromRealName(String realName) {
    if (realName.contains('.')) {
      final split = realName.split('.');
      return split.sublist(1).join('.');
    }
    return realName;
  }

  /// Resolves an existing page reference, preferring an ID over a display name.
  @useResult
  String? resolvePageId(String name) {
    final pages = getPagesWithNames();
    if (pages.any((entry) => entry.$2 == name)) return name;
    return pages.firstWhereOrNull((entry) => entry.$1 == name)?.$2;
  }

  @useResult
  Uint8List? getRawPage([String name = '']) =>
      getAsset('$kPagesArchiveDirectory/${resolvePageId(name) ?? name}.json');

  @useResult
  DocumentPage? getPage([String name = '']) {
    final data = getRawPage(name);
    if (data == null) {
      return null;
    }
    try {
      final content = utf8.decode(data);
      final json = jsonDecode(content) as Map<String, dynamic>;
      return DocumentPage.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  @useResult
  DocumentPage? getFirstPage() {
    final pageName = getPages(true).firstOrNull;
    return pageName == null ? null : getPage(pageName);
  }

  @useResult
  (NoteData, String) setPage(
    DocumentPage page, [
    String name = '',
    int? index,
    void Function(String oldName, String newName)? onPageRenamed,
  ]) {
    return setRawPage(
      utf8.encode(jsonEncode(page.toJson())),
      name,
      index,
      onPageRenamed,
    );
  }

  @useResult
  (NoteData, String) setRawPage(
    Uint8List content, [
    String name = '',
    int? index,
    void Function(String oldName, String newName)? onPageRenamed,
  ]) {
    final id = resolvePageId(name);
    if (id != null) return _writePage(id, content);
    return _insertPage(content, name, index, onPageRenamed);
  }

  (NoteData, String) _writePage(String id, Uint8List content) =>
      (setAsset('$kPagesArchiveDirectory/$id.json', content), id);

  // A new display name is literal, even if it matches another page's ID.
  (NoteData, String) _insertPage(
    Uint8List content,
    String displayName,
    int? index, [
    void Function(String oldName, String newName)? onPageRenamed,
  ]) {
    final data = index == null
        ? this
        : _realignPages(index, onPageRenamed: onPageRenamed);
    return data._writePage('${index ?? nextPageIndex}.$displayName', content);
  }

  @useResult
  NoteData _realignPages(
    int index, {
    void Function(String oldName, String newName)? onPageRenamed,
  }) {
    final pagesOrder = _getPagesOrder();
    final nextPages = pagesOrder
        .where((element) => element.$1 >= index)
        .toList();
    if (nextPages.isEmpty) return this;
    final nextPagesData = nextPages.map((e) => (e, getPage(e.$3))).toList();
    var noteData = this;
    noteData = noteData.removeAssets(
      nextPages.map((e) => '$kPagesArchiveDirectory/${e.$3}.json').toList(),
    );
    var nextIndex = index + 1;
    for (final ((_, lastName, oldFullName), data) in nextPagesData) {
      final newName = '$nextIndex.$lastName';
      noteData = noteData.setAsset(
        '$kPagesArchiveDirectory/$newName.json',
        utf8.encode(jsonEncode(data?.toJson())),
      );
      if (onPageRenamed != null && oldFullName != newName) {
        onPageRenamed(oldFullName, newName);
      }
      nextIndex++;
    }
    return noteData;
  }

  @useResult
  NoteData reorderPage(
    String page, [
    int? newIndex,
    void Function(String oldName, String newName)? onPageRenamed,
  ]) {
    newIndex ??= nextPageIndex;
    final pageName = resolvePageId(page);
    if (pageName == null || getPageIndex(pageName) == newIndex) return this;
    final data = getAsset('$kPagesArchiveDirectory/$pageName.json');
    if (data == null) return this;
    final displayName = getPageNameFromRealName(pageName);
    final (noteData, newId) = removeAsset(
      '$kPagesArchiveDirectory/$pageName.json',
    )._insertPage(data, displayName, newIndex, onPageRenamed);
    if (onPageRenamed != null && pageName != newId) {
      onPageRenamed(pageName, newId);
    }
    return noteData;
  }

  @useResult
  List<(int, String, String)> _getPagesOrder() =>
      getAssets('$kPagesArchiveDirectory/', true)
          .map((e) {
            if (e.contains('.')) {
              final split = e.split('.');
              return (
                int.tryParse(split.first) ?? -1,
                split.sublist(1).join('.'),
                e,
              );
            }
            return (-1, e, e);
          })
          .sorted((a, b) => a.$1.compareTo(b.$1));

  // Removing or moving a page can leave gaps in the stored indices.
  int get nextPageIndex => (_getPagesOrder().lastOrNull?.$1 ?? -1) + 1;

  @useResult
  List<String> getPages([bool realName = false]) =>
      _getPagesOrder().map((e) => realName ? e.$3 : e.$2).toList();

  @useResult
  List<(String, String)> getPagesWithNames() =>
      _getPagesOrder().map((e) => (e.$2, e.$3)).toList();

  @useResult
  Map<String, int> getPageIndices() => {
    for (final (index, _, id) in _getPagesOrder()) id: index,
  };

  @useResult
  int? getPageIndex(String page) =>
      _getPagesOrder().firstWhereOrNull((element) => element.$3 == page)?.$1;

  @useResult
  NoteData removePage(String page) => removeAssets(
    _getPagesOrder()
        .where((e) => e.$3 == page)
        .map((e) => '$kPagesArchiveDirectory/${e.$3}.json')
        .toList(),
  );

  String _findUniquePageName(
    String name, {
    String? excludeId,
    int firstSuffix = 2,
  }) {
    final existingNames = <String>{
      for (final (displayName, id) in getPagesWithNames())
        if (id != excludeId) displayName,
    };
    var candidate = name;
    while (existingNames.contains(candidate)) {
      candidate = '$name ${firstSuffix++}';
    }
    return candidate;
  }

  @useResult
  (NoteData, String) renamePage(String oldName, String newName) {
    final oldPageName = resolvePageId(oldName);
    if (oldPageName == null) return (this, oldName);
    final page = getAsset('$kPagesArchiveDirectory/$oldPageName.json');
    final index = getPageIndex(oldPageName);
    if (page == null || index == null) return (this, oldPageName);

    // Move only this page, keeping the indices of all other pages intact.
    final name = _findUniquePageName(newName, excludeId: oldPageName);
    final newPageName = '$index.$name';
    if (newPageName == oldPageName) return (this, oldPageName);
    return removeAsset('$kPagesArchiveDirectory/$oldPageName.json')
        ._writePage(newPageName, page);
  }

  @useResult
  DocumentInfo? getInfo() {
    final data = getAsset(kInfoArchiveFile);
    if (data == null) {
      return null;
    }
    final content = utf8.decode(data);
    try {
      final json = jsonDecode(content) as Map<String, dynamic>;
      return DocumentInfo.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  @useResult
  NoteData setInfo(DocumentInfo info) {
    final content = jsonEncode(info.toJson());
    return setAsset(kInfoArchiveFile, utf8.encode(content));
  }

  Iterable<String> getValidAssets() => validAssetPaths
      .expand((e) => getAssets(e).map((asset) => '$e/$asset'))
      .toList();

  Map<String, Uint8List> getAllAssets() {
    final Map<String, Uint8List> assets = {};
    for (final path in validAssetPaths) {
      for (final assetName in getAssets(path)) {
        final fullPath = '$path/$assetName';
        final data = getAsset(fullPath);
        if (data != null) {
          assets[fullPath] = data;
        }
      }
    }
    return assets;
  }

  (NoteData, String) importImage(Uint8List data, String fileExtension) =>
      importAsset(kImagesArchiveDirectory, data, fileExtension);

  bool containsImage(Uint8List data, String fileExtension) =>
      containsAsset(kImagesArchiveDirectory, data, fileExtension);

  (NoteData, String) importTexture(Uint8List data, String fileExtension) =>
      importAsset(kTexturesArchiveDirectory, data, fileExtension);

  bool containsTexture(Uint8List data, String fileExtension) =>
      containsAsset(kTexturesArchiveDirectory, data, fileExtension);

  (NoteData, String) importPdf(Uint8List data) =>
      importAsset(kPdfArchiveDirectory, data, 'pdf');

  @useResult
  Uint8List? getFont(String fontName) =>
      getAsset('$kFontsArchiveDirectory/$fontName') ??
      parent?.getFont(fontName);

  @useResult
  Uint8List? getBundledPackData(String packName) =>
      getAsset('$kPacksArchiveDirectory/$packName.bfly');

  @useResult
  NoteData? getBundledPack(String packName) {
    final data = getBundledPackData(packName);
    if (data == null) {
      return null;
    }
    try {
      return NoteData.fromData(data);
    } catch (e) {
      return null;
    }
  }

  @useResult
  NoteData setBundledPack(NoteData pack, [String? name]) {
    if (pack.type == NoteFileType.model) {
      throw ArgumentError('Models cannot be bundled as document packs');
    }
    final data = pack.exportAsBytes();
    return setAsset(
      '$kPacksArchiveDirectory/${name ?? pack.getMetadata()?.name}.bfly',
      data,
    );
  }

  @useResult
  NoteData removeBundledPack(String name) =>
      removeAsset('$kPacksArchiveDirectory/$name.bfly');

  @useResult
  Iterable<String> getBundledPacks() =>
      getAssets('$kPacksArchiveDirectory/', true);

  // Pack specific

  @useResult
  Iterable<String> _getPackAssets(String path, [bool recursive = true]) => {
    ...?parent?._getPackAssets(path, recursive),
    ...getAssets(path, recursive),
  };

  @useResult
  Iterable<String> getFonts() =>
      _getPackAssets('$kFontsArchiveDirectory/', false);

  @useResult
  NoteData setFont(String name, Uint8List font) =>
      setAsset('$kFontsArchiveDirectory/$name', font);

  @useResult
  NoteData removeFont(String name) =>
      removeAsset('$kFontsArchiveDirectory/$name');

  @useResult
  Iterable<String> getComponents() =>
      _getPackAssets('$kComponentsArchiveDirectory/');

  @useResult
  Iterable<NamedItem<ButterflyComponent>> getNamedComponents() =>
      getComponents().map((e) {
        final component = getComponent(e);
        if (component == null) return null;
        return NamedItem<ButterflyComponent>(name: e, item: component);
      }).nonNulls;

  @useResult
  ButterflyComponent? getComponent(String componentName) {
    final data = getAsset('$kComponentsArchiveDirectory/$componentName.json');
    if (data == null) return parent?.getComponent(componentName);
    try {
      final content = utf8.decode(data);
      final json = jsonDecode(content) as Map<String, dynamic>;
      return ButterflyComponent.fromJson(json);
    } catch (e) {
      return parent?.getComponent(componentName);
    }
  }

  @useResult
  NoteData setComponent(String name, ButterflyComponent component) => setAsset(
    '$kComponentsArchiveDirectory/$name.json',
    utf8.encode(jsonEncode(component.toJson())),
  );

  @useResult
  NoteData removeComponent(String name) =>
      removeAsset('$kComponentsArchiveDirectory/$name.json');

  @useResult
  Iterable<String> getTextures() =>
      _getPackAssets('$kTexturesArchiveDirectory/', false);

  @useResult
  Uint8List? getTexture(String textureName) =>
      getAsset('$kTexturesArchiveDirectory/$textureName') ??
      parent?.getTexture(textureName);

  @useResult
  NoteData setTexture(String name, Uint8List texture) =>
      setAsset('$kTexturesArchiveDirectory/$name', texture);

  @useResult
  NoteData removeTexture(String name) =>
      removeAsset('$kTexturesArchiveDirectory/$name');

  @useResult
  Iterable<String> getStyles() => _getPackAssets('$kStylesArchiveDirectory/');

  @useResult
  Iterable<NamedItem<TextStyleSheet>> getNamedStyles() => getStyles().map((e) {
    final style = getStyle(e);
    if (style == null) return null;
    return NamedItem<TextStyleSheet>(name: e, item: style);
  }).nonNulls;

  @useResult
  TextStyleSheet? getStyle(String styleName) {
    final data = getAsset('$kStylesArchiveDirectory/$styleName.json');
    if (data == null) return parent?.getStyle(styleName);
    try {
      final content = utf8.decode(data);
      final json = jsonDecode(content) as Map<String, dynamic>;
      return TextStyleSheet.fromJson(json);
    } catch (e) {
      return parent?.getStyle(styleName);
    }
  }

  @useResult
  NoteData setStyle(String name, TextStyleSheet style) {
    final content = jsonEncode(style.toJson());
    return setAsset(
      '$kStylesArchiveDirectory/$name.json',
      utf8.encode(content),
    );
  }

  @useResult
  NoteData removeStyle(String name) =>
      removeAsset('$kStylesArchiveDirectory/$name.json');

  @useResult
  Iterable<String> getPalettes() =>
      _getPackAssets('$kPalettesArchiveDirectory/');

  @useResult
  Iterable<NamedItem<ColorPalette>> getNamedPalettes() =>
      getPalettes().map((e) {
        final palette = getPalette(e);
        if (palette == null) return null;
        return NamedItem<ColorPalette>(name: e, item: palette);
      }).nonNulls;

  @useResult
  ColorPalette? getPalette(String paletteName) {
    final data = getAsset('$kPalettesArchiveDirectory/$paletteName.json');
    if (data == null) return parent?.getPalette(paletteName);
    try {
      final content = utf8.decode(data);
      final json = jsonDecode(content) as Map<String, dynamic>;
      return ColorPalette.fromJson(json);
    } catch (e) {
      return parent?.getPalette(paletteName);
    }
  }

  @useResult
  NoteData setPalette(String name, ColorPalette palette) {
    final content = jsonEncode(palette.toJson());
    return setAsset(
      '$kPalettesArchiveDirectory/$name.json',
      utf8.encode(content),
    );
  }

  @useResult
  NoteData removePalette(String name) =>
      removeAsset('$kPalettesArchiveDirectory/$name.json');

  @useResult
  Iterable<String> getToolbars() =>
      _getPackAssets('$kToolbarsArchiveDirectory/');

  @useResult
  Iterable<NamedItem<Toolbar>> getNamedToolbars() => getToolbars().map((e) {
    final toolbar = getToolbar(e);
    if (toolbar == null) return null;
    return NamedItem<Toolbar>(name: e, item: toolbar);
  }).nonNulls;

  @useResult
  Toolbar? getToolbar(String toolbarName) {
    final data = getAsset('$kToolbarsArchiveDirectory/$toolbarName.json');
    if (data == null) return parent?.getToolbar(toolbarName);
    try {
      final content = utf8.decode(data);
      final json = jsonDecode(content) as Map<String, dynamic>;
      return Toolbar.fromJson(json);
    } catch (e) {
      return parent?.getToolbar(toolbarName);
    }
  }

  @useResult
  NoteData setToolbar(String name, Toolbar toolbar) {
    final content = jsonEncode(toolbar.toJson());
    return setAsset(
      '$kToolbarsArchiveDirectory/$name.json',
      utf8.encode(content),
    );
  }

  @useResult
  NoteData removeToolbar(String name) =>
      removeAsset('$kToolbarsArchiveDirectory/$name.json');

  @useResult
  Iterable<String> getToolPresets() =>
      _getPackAssets('$kToolPresetsArchiveDirectory/');

  @useResult
  Iterable<NamedItem<Tool>> getNamedToolPresets() => getToolPresets().map((e) {
    final tool = getToolPreset(e);
    if (tool == null) return null;
    return NamedItem<Tool>(name: e, item: tool);
  }).nonNulls;

  @useResult
  Tool? getToolPreset(String presetName) {
    final parentTool = parent?.getToolPreset(presetName);
    final data = getAsset('$kToolPresetsArchiveDirectory/$presetName.json');
    if (data == null) {
      return parentTool;
    }
    try {
      final content = utf8.decode(data);
      final json = jsonDecode(content) as Map<String, dynamic>;
      final tool = Tool.fromJson(json);
      if (parentTool != null && tool.runtimeType != parentTool.runtimeType) {
        return parentTool;
      }
      return tool;
    } catch (e) {
      return parentTool;
    }
  }

  @useResult
  NoteData setToolPreset(String name, Tool tool) {
    final content = jsonEncode(tool.toJson());
    return setAsset(
      '$kToolPresetsArchiveDirectory/$name.json',
      utf8.encode(content),
    );
  }

  @useResult
  NoteData removeToolPreset(String name) =>
      removeAsset('$kToolPresetsArchiveDirectory/$name.json');

  @useResult
  String toJson() {
    return base64Encode(exportAsBytes());
  }

  (NoteData, String) addPage(
    DocumentPage page,
    String name, {
    int? index,
    bool addNumber = true,
  }) {
    final String current;
    if (name.isEmpty) {
      final existingNames = getPages().toSet();
      var i = 1;
      while (existingNames.contains(i.toString())) {
        i++;
      }
      current = i.toString();
    } else {
      current = _findUniquePageName(name, firstSuffix: addNumber ? 1 : 2);
    }

    return _insertPage(utf8.encode(jsonEncode(page.toJson())), current, index);
  }

  NoteData undoDelete(String path) {
    final removed = Set<String>.from(state.removed)..remove(path);
    return updateState(state.copyWith(removed: removed));
  }

  NoteFile toFile({bool isTextBased = false}) =>
      NoteFile(isTextBased ? exportAsTextBytes() : exportAsBytes());

  Map<String, dynamic> exportAsText() => convertDocumentToText(this);
  Uint8List exportAsTextBytes() =>
      utf8.encode(JsonEncoder.withIndent('\t').convert(exportAsText()));
}
