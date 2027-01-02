import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/services/asset.dart';
import 'package:butterfly/helpers/page.dart';
import 'package:butterfly/helpers/svg.dart';
import 'package:butterfly/helpers/pdf.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly_api/butterfly_text.dart' as text;
import 'package:flutter/foundation.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/dialogs/import/confirmation.dart';
import 'package:butterfly/dialogs/import/note.dart';
import 'package:butterfly/dialogs/load.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:lw_sysapi/lw_sysapi.dart';
import 'package:material_leap/material_leap.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;

import '../api/save.dart';
import '../cubits/settings.dart';
import '../dialogs/export/batch.dart';
import '../dialogs/import/pages.dart';
import '../helpers/element.dart';
import '../helpers/rect.dart';
import 'onenote.dart';

enum _OneNoteXpsFallback { manual, skipAll }

enum _OneNoteManualXpsAction { selectPdf, exportAgain, skipFile, skipAll }

Renderer<PadElement> placeImportedRenderer(
  Renderer<PadElement> renderer,
  CameraTransform placement,
) =>
    (placement.rotation == 0
        ? renderer.transform(position: placement.position)
        : renderer.transform(
            center: placement.localToGlobal(
              renderer.rect?.center ?? Offset.zero,
            ),
            rotation: -placement.rotation * 180 / pi,
          )) ??
    renderer;

PadElement placeImportedElement(
  Renderer<PadElement> renderer,
  CameraTransform placement,
) {
  final placed = placeImportedRenderer(renderer, placement);
  final element = placed.element;
  if (placed != renderer) placed.dispose();
  return element;
}

Area placeImportedArea(Area area, CameraTransform placement) {
  if (placement.rotation == 0) {
    return area.copyWith(
      position: area.position + placement.position.toPoint(),
    );
  }
  final bounds = placement.localToGlobalRect(area.rect);
  return area.copyWith(
    position: bounds.topLeft.toPoint(),
    width: bounds.width,
    height: bounds.height,
  );
}

Future<void> prepareImportedRenderers(
  Iterable<Renderer<PadElement>> renderers,
  DocumentLoadSuccess state,
  TransformCubit camera,
) => Future.wait(
  renderers.whereType<GenericTextRenderer>().map(
    (renderer) =>
        renderer.setup(camera, state.data, state.assetService, state.page),
  ),
);

// While combining files, a preset points at an imported page by name, or at
// the placement page with an empty string. addPage supplies the actual IDs.
class _ImportLayout {
  final areas = <Area>[];
  final pages = <(String, DocumentPage)>[];
  final presets = <ExportPreset>[];
  final Set<String> _areaNames;
  final _pageNames = <String>{};

  _ImportLayout({DocumentPage? page}) : _areaNames = page?.getAreaNames() ?? {};

  void append(ImportResult result, [CameraTransform? placement]) {
    Area place(Area area) =>
        placement == null ? area : placeImportedArea(area, placement);

    final areaNames = <String, String>{};
    for (final area in result.areas) {
      final name = reserveUniqueName(
        _areaNames,
        area.name.isEmpty ? 'Area' : area.name,
      );
      areaNames[area.name] = name;
      areas.add(place(area).copyWith(name: name));
    }
    final pageNames = <String, String>{};
    for (final (base, page) in result.pages) {
      var name = base ?? '';
      if (base != null && base.isNotEmpty) {
        var suffix = 1;
        while (!_pageNames.add(name)) {
          name = '$base ${suffix++}';
        }
        pageNames[base] = name;
      }
      pages.add((name, page));
    }
    for (final preset in result.exportPresets) {
      presets.add(
        preset.copyWith(
          areas: [
            for (final entry in preset.areas)
              if (entry.page.isEmpty)
                entry.copyWith(
                  name: areaNames[entry.name] ?? entry.name,
                  area: entry.area == null ? null : place(entry.area!),
                )
              else
                entry.copyWith(page: pageNames[entry.page] ?? entry.page),
          ],
        ),
      );
    }
  }
}

class ImportResult {
  final ImportService service;
  final NoteData? document;
  final NoteFile? file;
  final List<PadElement> elements;
  // Opening a ready document returns it directly. Only merging it into
  // another note needs the individual pages, assets and bundled packs.
  final Map<String, Uint8List>? _assets;
  late final Map<String, Uint8List> assets =
      _assets ?? document!.getAllAssets();
  final List<(String?, DocumentPage)>? _pages;
  late final List<(String?, DocumentPage)> pages =
      _pages ??
      document!
          .getPages(true)
          .map((e) {
            final page = document!.getPage(e);
            if (page == null) return null;
            return (NoteData.getPageNameFromRealName(e), page);
          })
          .nonNulls
          .toList();
  final List<Area> areas;
  final List<NoteData>? _packs;
  late final List<NoteData> packs =
      _packs ??
      document!
          .getBundledPacks()
          .map((e) => document!.getBundledPack(e))
          .nonNulls
          .toList();
  final bool choosePosition;
  final bool documentReady;
  final List<ExportPreset> exportPresets;

  ImportResult({
    required this.service,
    required this.document,
    this.file,
    this.elements = const [],
    Map<String, Uint8List> this._assets = const {},
    List<(String?, DocumentPage)> this._pages = const [],
    this.areas = const [],
    List<NoteData> this._packs = const [],
    this.exportPresets = const [],
    this.choosePosition = false,
  }) : documentReady = false;
  ImportResult.ready({required this.service, required NoteData this.document})
    : file = null,
      elements = const [],
      _assets = null,
      _pages = null,
      _packs = null,
      areas = const [],
      exportPresets = const [],
      choosePosition = false,
      documentReady = true;
  ImportResult.file({required ImportService service, required NoteFile file})
    : this(service: service, document: null, file: file);

  bool _isArchiveAssetPath(String path) =>
      validAssetPaths.any((e) => path.startsWith('$e/'));

  Map<String, Uint8List> get _archiveAssets => Map.fromEntries(
    assets.entries.where((entry) => _isArchiveAssetPath(entry.key)),
  );

  Map<String, Uint8List> get _importAssets => Map.fromEntries(
    assets.entries.where((entry) => !_isArchiveAssetPath(entry.key)),
  );

  Future<NoteData> export() async {
    final currentDocument = this.document;
    if (documentReady && currentDocument != null) {
      return currentDocument;
    }
    var document =
        currentDocument ??
        DocumentDefaults.createDocument(createDefaultPage: false);
    for (final MapEntry(key: path, value: data) in _archiveAssets.entries) {
      document = document.setAsset(path, data);
    }
    final importAssets = _importAssets;
    final state = service._getState();
    var pageName = state?.pageName ?? document.getPages(true).firstOrNull ?? '';
    var page =
        state?.page ??
        document.getPage(pageName) ??
        DocumentDefaults.createPage();
    final info = document.getInfo() ?? DocumentDefaults.createInfo();
    List<PadElement> imported;
    (document, imported) = await importAssetsAsync(
      document,
      elements,
      assets: importAssets,
    );
    final layout = _ImportLayout(page: page)..append(this);
    if (imported.isNotEmpty || layout.areas.isNotEmpty) {
      page = page.copyWith(
        areas: [...page.areas, ...layout.areas],
        layers: [
          ...page.layers,
          if (imported.isNotEmpty)
            DocumentLayer(content: imported, id: createUniqueId()),
        ],
      );
      (document, pageName) = document.setPage(page, pageName);
    }
    final pageIds = {'': pageName};
    for (final (name, page) in layout.pages) {
      final layers = <DocumentLayer>[];
      for (final layer in page.layers) {
        List<PadElement> imported;
        (document, imported) = await importAssetsAsync(
          document,
          layer.content,
          assets: importAssets,
        );
        layers.add(layer.copyWith(id: createUniqueId(), content: imported));
      }
      final (updated, id) = document.addPage(
        page.copyWith(layers: layers),
        name,
      );
      document = updated;
      if (name.isNotEmpty) pageIds[name] = id;
    }
    if (layout.presets.isNotEmpty) {
      document = document.setInfo(
        info.withImportedPresets(layout.presets, pageIds),
      );
    }
    for (final pack in packs) {
      document = document.setBundledPack(pack);
    }
    return document;
  }

  Future<void> submit({
    bool? choosePosition,
    String? pageName,
    String? layer,
    Offset? position,
    double viewportRotation = 0,
  }) async {
    choosePosition ??= this.choosePosition;
    final state = service._getState();
    final context = service.context;
    final bloc = service.bloc;
    if (state == null || bloc == null || bloc.isClosed || !context.mounted) {
      return;
    }

    void commit(
      DocumentLoadSuccess state,
      CameraTransform? placement,
      List<PadElement> placedElements,
    ) {
      final targetPage = pageName ?? state.pageName;
      final layout = _ImportLayout(
        page: exportPresets.isEmpty
            ? null
            : targetPage == state.pageName
            ? state.page
            : state.data.getPage(targetPage),
      )..append(this, placement);

      // Keep each preset in the same undo step as the content it references.
      final pagePresets = <ExportPreset>[];
      final placementPresets = <ExportPreset>[];
      for (final preset in layout.presets) {
        if (layout.pages.isNotEmpty &&
            preset.areas.any((area) => area.page.isNotEmpty)) {
          pagePresets.add(preset);
        } else {
          placementPresets.add(preset);
        }
      }

      // Asset and metadata events publish synchronously. ElementsCreated and
      // PagesAdded then import their assets under the same edit lock, in order.
      for (final MapEntry(key: path, value: data) in _archiveAssets.entries) {
        bloc.add(AssetUpdated(path, data));
      }
      for (final pack in packs) {
        bloc.add(PackAdded(pack));
      }
      if (layout.areas.isNotEmpty) {
        bloc.add(
          AreasCreated([
            for (final area in layout.areas)
              AreaPreset(page: targetPage, area: area),
          ]),
        );
      }
      if (placedElements.isNotEmpty) {
        bloc.add(
          ElementsCreated(
            placedElements,
            assets: _importAssets,
            pageName: targetPage,
            layer: layer ?? state.currentLayer,
            exportPresets: placementPresets.isEmpty ? null : placementPresets,
          ),
        );
      } else if (placementPresets.isNotEmpty) {
        for (final preset in state.info.resolveImportedPresets(
          placementPresets,
          {'': targetPage},
        )) {
          bloc.add(ExportPresetCreated(preset.name, preset.areas));
        }
      }
      if (layout.pages.isNotEmpty) {
        bloc.add(
          CopiedPages(
            [
              for (final (name, page) in layout.pages)
                PageAddedDetails(page: page, name: name),
            ],
            targetPage: targetPage,
            exportPresets: pagePresets,
          ),
        );
      }
    }

    if (choosePosition && (elements.isNotEmpty || areas.isNotEmpty)) {
      final controller = bloc.editorController;
      controller.toolCubit.resetSelection();
      final tool = ImportTool(
        elements: elements,
        areas: areas,
        assets: _importAssets,
      );
      // Wait until placement before changing the document. Adding pages now
      // would switch away from the destination and discard the temporary tool.
      final handler = ImportHandler(tool, onPlace: commit);
      await handler.prepare(state, controller.transformCubit);
      if (!service._isCurrentTarget(state)) {
        handler.dispose(bloc);
        return;
      }
      await controller.toolCubit.changeTemporaryHandler(
        context,
        controller,
        tool,
        handler: handler,
        bloc: bloc,
        temporaryState: .removeAfterRelease,
      );
      return;
    }
    var placedElements = elements;
    CameraTransform? placement;
    if (position != null &&
        viewportRotation != 0 &&
        (elements.isNotEmpty || areas.isNotEmpty)) {
      // Explicit-position imports already have their origin at the pointer.
      final transform = const CameraTransform().withRotation(
        viewportRotation,
        position,
      );
      placement = transform;
      final renderers = elements
          .map(Renderer<PadElement>.fromInstance)
          .toList();
      try {
        if (renderers.any((renderer) => renderer is GenericTextRenderer)) {
          await prepareImportedRenderers(renderers, state, bloc.transformCubit);
        }
        placedElements = renderers
            .map((renderer) => placeImportedElement(renderer, transform))
            .toList();
      } finally {
        for (final renderer in renderers) {
          renderer.dispose();
        }
      }
      // A drop can explicitly target an offscreen page. Implicit imports
      // belong to the page and layer active before renderer preparation.
      if (bloc.isClosed || !context.mounted) return;
      if (pageName == null && !service._isCurrentTarget(state)) return;
    }
    commit(state, placement, placedElements);
  }
}

class ImportService(
  final BuildContext context, {
  final DocumentBloc? bloc,
  final ExternalStorage? storage,
  final String? path,
  final bool useDefaultStorage = true,
  // The import finished without a document and needs no further error UI.
  final VoidCallback? onImportHandled,
  final bool rethrowImportErrors = false,
}) {
  Future<void> _showImportError(Object error, StackTrace stackTrace) {
    if (rethrowImportErrors) Error.throwWithStackTrace(error, stackTrace);
    if (!context.mounted) return Future.value();
    return showDialog<void>(
      context: context,
      builder: (context) => UnknownImportConfirmationDialog(
        message: error.toString(),
        stackTrace: stackTrace,
      ),
    );
  }

  ImportResult? _handled() {
    onImportHandled?.call();
    return null;
  }

  static final clipboardTypes = List<String>.unmodifiable(
    AssetFileType.values.expand((type) => type.getMimeTypes()).toSet(),
  );

  DocumentLoadSuccess? _getState() => bloc?.state is DocumentLoadSuccess
      ? (bloc?.state as DocumentLoadSuccess)
      : null;
  EditorController? get editorController => bloc?.editorController;
  SettingsCubit getSettingsCubit() => context.read<SettingsCubit>();
  ButterflySettings getSettings() => getSettingsCubit().state;
  ButterflyFileSystem getFileSystem() => context.read<ButterflyFileSystem>();
  DocumentFileSystem getDocumentSystem() => useDefaultStorage
      ? getFileSystem().buildDefaultDocumentSystem()
      : getFileSystem().buildDocumentSystem(storage);
  TemplateFileSystem getTemplateFileSystem() => useDefaultStorage
      ? getFileSystem().buildDefaultTemplateSystem()
      : getFileSystem().buildTemplateSystem(storage);
  PackFileSystem getPackFileSystem() => useDefaultStorage
      ? getFileSystem().buildDefaultPackSystem()
      : getFileSystem().buildPackSystem(storage);
  ExternalStorage? get effectiveStorage =>
      useDefaultStorage ? getSettings().getDefaultRemote() : storage;
  Future<NamedItem<text.TextStyleSheet>?> findStyleSheet() async {
    return (await getFileSystem().findDefaultStyleSheet(effectiveStorage))
        ?.toNamed();
  }

  static AssetFileType? _fileType(String type) {
    final normalizedType = type.toLowerCase();
    return AssetFileType.values.firstWhereOrNull(
      (element) =>
          element.isMimeType(normalizedType) ||
          element.getFileExtensions().contains(normalizedType) ||
          element.name.toLowerCase() == normalizedType,
    );
  }

  // PDFs supply their own pages. If imported as elements, export creates
  // the first page when it places them. Existing notes and templates keep theirs.
  static NoteData createImportDocument(String type, {String name = ''}) =>
      DocumentDefaults.createDocument(
        name: name,
        createDefaultPage: _fileType(type) != AssetFileType.pdf,
      );

  @useResult
  Future<ImportResult?> load({
    String type = '',
    Object? data,
    NoteData? document,
    bool preserveEncrypted = false,
  }) async {
    final location = bloc?.editorController.saveCubit.state.location;
    Uint8List? bytes;
    final fs = getDocumentSystem();
    if (data is Uint8List) {
      bytes = data;
    } else if (data is String) {
      bytes = Uint8List.fromList(utf8.encode(data));
    } else if (data is FileSystemFile<NoteData>) {
      bytes = Uint8List.fromList(data.data?.exportAsBytes() ?? []);
    } else if (data is FileSystemFile<NoteFile>) {
      bytes = data.data?.data;
    } else if (location != null) {
      bytes = await fs.loadAbsolute(location.path);
    } else if (data is List) {
      bytes = Uint8List.fromList(List<int>.from(data));
    } else if (data is NoteData) {
      if (data.getMetadata()?.type == NoteFileType.pack) {
        return _importPack(data);
      }
      return _importDocument(data, document: document, advanced: false);
    } else if (data is NoteFile) {
      bytes = data.data;
    }
    final fileType = type.isEmpty ? AssetFileType.note : _fileType(type);
    if (fileType == null) {
      await showDialog(
        context: context,
        builder: (context) => UnknownImportConfirmationDialog(
          message: AppLocalizations.of(context).unknownImportType,
        ),
      );
      return null;
    }
    if (bytes == null) return null;
    // Standalone packs belong in the library, even when a template is supplied.
    if (fileType == AssetFileType.note || fileType == AssetFileType.textNote) {
      return importBfly(
        bytes,
        advanced: false,
        preserveEncrypted: preserveEncrypted,
      );
    }
    return import(
      fileType,
      bytes,
      document: document,
      advanced: false,
      preserveEncrypted: preserveEncrypted,
    );
  }

  @useResult
  Future<ImportResult?> import(
    AssetFileType type,
    Uint8List bytes, {
    NoteData? document,
    Offset? position,
    bool advanced = true,
    DocumentFileSystem? fileSystem,
    TemplateFileSystem? templateSystem,
    PackFileSystem? packSystem,
    String? name,
    bool preserveEncrypted = false,
  }) async {
    final realDocument =
        document ?? bloc?.state.data ?? createImportDocument(type.name);
    return switch (type) {
      .note || AssetFileType.textNote => importBfly(
        bytes,
        document: document,
        position: position,
        advanced: advanced,
        templateSystem: templateSystem,
        packSystem: packSystem,
        name: name,
        preserveEncrypted: preserveEncrypted,
      ),
      .image => importImage(bytes, realDocument, position: position),
      .svg => importSvg(bytes, realDocument, position: position),
      .markdown => importText(
        bytes,
        realDocument,
        position: position,
        isMarkdown: true,
      ),
      .pdf => importPdf(
        bytes,
        realDocument,
        position: position,
        advanced: advanced,
        name: name,
      ),
      .page => importPage(bytes, realDocument, position: position),
      .xopp => importXopp(bytes, realDocument, position: position),
      .oneNote => importOneNote(
        bytes,
        isPackage: false,
        document: document,
        advanced: advanced,
        name: name,
      ),
      .oneNotePackage => importOneNote(
        bytes,
        isPackage: true,
        document: document,
        advanced: advanced,
        name: name,
      ),
      .archive => importArchive(
        bytes,
        fileSystem: fileSystem,
      ).then((success) => success ? _handled() : null),
      .rawText => importText(
        bytes,
        realDocument,
        position: position,
        isMarkdown: false,
      ),
    };
  }

  @useResult
  Future<ImportResult?> importContents(
    Iterable<NamedClipboardContent> contents, {
    required NoteData document,
    Offset? position,
    bool advanced = true,
    void Function(Object)? onError,
  }) async {
    final files = <(AssetFileType, Uint8List, String?)>[];
    for (final item in contents) {
      final type = item.content.type == ClipboardMimeTypes.html
          ? null
          : AssetFileTypeHelper.fromFileExtension(
                  p.extension(item.name ?? ''),
                ) ??
                (item.name != null &&
                        item.content.type == 'application/octet-stream'
                    ? null
                    : AssetFileTypeHelper.fromMime(item.content.type));
      if (type == null) {
        onError?.call(
          FormatException('Unsupported import type: ${item.content.type}'),
        );
      } else {
        files.add((
          type,
          item.content.data,
          item.name == null ? null : p.basenameWithoutExtension(item.name!),
        ));
      }
    }
    return importBatch(
      files,
      document: document,
      position: position,
      advanced: advanced,
    );
  }

  bool _isCurrentTarget(DocumentLoadSuccess target) {
    if (!context.mounted || bloc?.isClosed != false) return false;
    final current = _getState();
    return current?.pageName == target.pageName &&
        current?.currentLayer == target.currentLayer;
  }

  Future<void> pasteClipboard(
    DocumentLoadSuccess target, {
    Offset? position,
    double viewportRotation = 0,
  }) async {
    if (!_isCurrentTarget(target)) return;
    try {
      final result = await importClipboard(target.data, position: position);
      if (result == null || !_isCurrentTarget(target)) return;
      await result.submit(
        position: position,
        viewportRotation: viewportRotation,
      );
    } catch (error, stackTrace) {
      if (_isCurrentTarget(target)) await _showImportError(error, stackTrace);
    }
  }

  @useResult
  Future<ImportResult?> importClipboard(
    NoteData document, {
    Offset? position,
    bool advanced = true,
  }) async {
    final clipboard = context.read<ClipboardManager>();
    final content = await clipboard.getContent(types: clipboardTypes);
    if (content == null || !context.mounted || bloc?.isClosed == true) {
      return null;
    }
    return importContents(
      [(name: null, content: content)],
      document: document,
      position: position,
      advanced: advanced,
    );
  }

  @useResult
  Future<ImportResult?> importBfly(
    Uint8List bytes, {
    NoteData? document,
    Offset? position,
    bool advanced = true,
    TemplateFileSystem? templateSystem,
    PackFileSystem? packSystem,
    String? name,
    bool preserveEncrypted = false,
  }) async {
    try {
      final file = NoteFile(bytes);
      final encrypted = file.isEncrypted();
      if (encrypted && preserveEncrypted) {
        return ImportResult.file(service: this, file: file);
      }
      NoteData? data;
      if (encrypted) {
        final savedPassword = readConnectionEncryptionPassword(
          effectiveStorage,
        );
        if (savedPassword != null) data = file.load(password: savedPassword);
        if (data == null || !data.isValid) {
          final strings = AppLocalizations.of(context);
          data = await _promptForPassword(
            title: strings.encrypted,
            retryTitle: strings.incorrectPassword,
            unlock: (password) {
              final archive = ZipDecoder().decodeBytes(
                bytes,
                password: password,
              );
              // Read before getMetadata() turns password errors into null.
              archive.findFile(kMetaArchiveFile)?.getContent();
              return NoteData.fromArchive(archive, password: password);
            },
          );
          if (data == null) return _handled();
        }
      } else {
        data = file.load();
      }
      if (data == null || !data.isValid) {
        if (!encrypted && data != null) {
          final archive = ZipDecoder().decodeBytes(bytes);
          return await _importArchive(archive, bytes) ? _handled() : null;
        }
        await showDialog(
          context: context,
          builder: (context) => UnknownImportConfirmationDialog(
            message: AppLocalizations.of(context).unknownImportType,
          ),
        );
        return _handled();
      }
      final type = data.getMetadata()?.type;
      return await switch (type) {
        .document => _importDocument(
          data,
          document: document,
          advanced: advanced,
        ),
        .template => _importTemplate(data, templateSystem),
        .pack => _importPack(data, document, packSystem, name),
        _ => showDialog(
          context: context,
          builder: (context) => UnknownImportConfirmationDialog(
            message: AppLocalizations.of(context).unknownImportType,
          ),
        ).then((value) => null),
      };
    } catch (e, stackTrace) {
      await _showImportError(e, stackTrace);
    }
    return null;
  }

  Future<ImportResult?> _importDocument(
    NoteData data, {
    NoteData? document,
    bool advanced = true,
  }) async {
    if (advanced) {
      final pages = data.getPagesWithNames();
      final packs = data.getBundledPacks().toList();
      final callback = await showDialog<NoteDialogCallback>(
        context: context,
        builder: (context) => NoteImportDialog(pages: pages, packs: packs),
      );
      if (callback == null) return null;
      final omitted = [
        for (final (_, id) in pages)
          if (!callback.pageIds.contains(id)) id,
      ];
      final excluded = <String>{
        for (final id in omitted) '$kPagesArchiveDirectory/$id.json',
        for (final pack in packs)
          if (!callback.packs.contains(pack))
            '$kPacksArchiveDirectory/$pack.bfly',
      };
      if (omitted.isNotEmpty) {
        // A preview or an image used only on an omitted page must not be
        // copied into the destination along with the selected pages.
        excluded.add(kThumbnailArchiveFile);
        final assets = data.getValidAssets().toSet();
        if (assets.isNotEmpty) {
          // Keep unrelated files stored in the document's asset library.
          assets.retainAll(
            omitted.expand(
              (id) => data.getPage(id)?.sources ?? const <String>{},
            ),
          );
          for (final id in callback.pageIds) {
            final page = data.getPage(id);
            if (page != null) assets.removeAll(page.sources);
          }
          for (final tool in data.getInfo()?.tools ?? const <Tool>[]) {
            assets.removeAll(tool.sources);
          }
          excluded.addAll(assets);
        }
      }
      if (excluded.isNotEmpty) data = data.removeAssets(excluded);
    }
    return ImportResult.ready(service: this, document: data);
  }

  @useResult
  Future<ImportResult?> importPage(
    Uint8List bytes,
    NoteData document, {
    Offset? position,
  }) async {
    try {
      final page = DocumentPageDataExtension.fromDataJson(
        json.decode(utf8.decode(bytes)),
      );
      return await _importPage(page, document, position);
    } catch (e, stackTrace) {
      await _showImportError(e, stackTrace);
    }
    return null;
  }

  Future<ImportResult?> _importPage(
    DocumentPage? page,
    NoteData document, [
    Offset? position,
  ]) async {
    final firstPos = position ?? Offset.zero;
    if (page == null) return null;
    final areas = page.areas
        .map((e) => e.copyWith(position: e.position + firstPos.toPoint()))
        .toList();

    final renderers = page.content
        .map((e) => e.copyWith(id: createUniqueId()))
        .map((e) => Renderer.fromInstance(e))
        .toList();
    final transformCubit = TransformCubit(1, position: firstPos);
    final assetService = AssetService();
    await Future.wait(
      renderers.map(
        (e) async =>
            await e.setup(transformCubit, document, assetService, page),
      ),
    );
    assetService.dispose();
    final content = renderers
        .map(
          (e) =>
              e.transform(position: firstPos, relative: true)?.element ??
              e.element,
        )
        .toList();
    return ImportResult(
      service: this,
      document: document,
      elements: content,
      areas: areas,
      choosePosition: position == null,
    );
  }

  Future<ImportResult?> _importTemplate(
    NoteData template, [
    TemplateFileSystem? templateSystem,
  ]) async {
    final metadata = template.getMetadata();
    templateSystem ??= getTemplateFileSystem();
    if (metadata == null) return null;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) =>
          TemplateImportConfirmationDialog(template: metadata),
    );
    if (!context.mounted || result != true) return _handled();
    await templateSystem.createFile(template.name ?? '', template);
    return ImportResult(service: this, document: template.createDocument());
  }

  Future<ImportResult?> _importPack(
    NoteData pack, [
    NoteData? document,
    PackFileSystem? packSystem,
    String? name,
  ]) async {
    final metadata = pack.getMetadata();
    if (metadata == null) return null;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => PackImportConfirmationDialog(pack: metadata),
    );
    if (!context.mounted) return null;
    if (result == true) {
      if (document != null) {
        return ImportResult(service: this, document: document, packs: [pack]);
      }
      final fallback = metadata.name.trim().isEmpty ? 'pack' : metadata.name;
      final fileName = sanitizeExportFileName(
        name?.trim().isNotEmpty == true ? name : fallback,
      );
      if (packSystem == null) {
        await getFileSystem().createPack(
          pack,
          name: fileName,
          storage: effectiveStorage,
        );
      } else {
        await packSystem.initialize();
        await packSystem.createFile(
          fileName.endsWith('.bfly') ? fileName : '$fileName.bfly',
          pack,
        );
      }
    }
    return _handled();
  }

  @useResult
  Future<ImportResult?> importBatch(
    Iterable<(AssetFileType, Uint8List, String?)> files, {
    required NoteData document,
    Offset? position,
    bool advanced = true,
  }) async {
    final results = <ImportResult>[];
    for (final (type, bytes, name) in files) {
      final result = await import(
        type,
        bytes,
        document: document,
        position: position,
        advanced: advanced,
        name: name,
      );
      if (result != null) results.add(result);
    }
    if (results.length <= 1) return results.firstOrNull;

    final elements = <PadElement>[];
    final layout = _ImportLayout();
    var y = 0.0;
    for (final result in results) {
      final placement = CameraTransform(1, Offset(0, y));
      Rect? bounds;
      void include(Rect rect) => bounds = bounds?.expandToInclude(rect) ?? rect;
      for (final area in result.areas) {
        include(area.rect);
      }
      for (final element in result.elements) {
        final renderer = Renderer<PadElement>.fromInstance(element);
        try {
          if (renderer case final GenericTextRenderer text) {
            text.layoutText(document);
          }
          if (renderer.rect case final rect?) include(rect);
          elements.add(placeImportedElement(renderer, placement));
        } finally {
          renderer.dispose();
        }
      }
      layout.append(result, placement);
      y += bounds?.height ?? 0;
    }
    return ImportResult(
      service: this,
      document: document,
      elements: elements,
      areas: layout.areas,
      assets: {for (final result in results) ...result.assets},
      pages: layout.pages,
      packs: results.expand((e) => e.packs).toList(),
      exportPresets: layout.presets,
      choosePosition: results.any((e) => e.choosePosition),
    );
  }

  @useResult
  Future<ImportResult?> importImage(
    Uint8List bytes,
    NoteData document, {
    Offset? position,
  }) async {
    try {
      final screen = MediaQuery.sizeOf(context);
      final firstPos = position ?? Offset.zero;
      final codec = await ui.instantiateImageCodec(bytes);
      final ui.Image image;
      try {
        image = (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }

      final double height, width;
      final ByteData? newBytes;
      try {
        height = image.height.toDouble();
        width = image.width.toDouble();
        newBytes = await image.toByteData(format: ui.ImageByteFormat.png);
      } finally {
        image.dispose();
      }
      if (newBytes == null) return null;
      final state = _getState();
      final newData = newBytes.buffer.asUint8List();
      final dataPath = Uri.dataFromBytes(
        newData,
        mimeType: 'image/png',
      ).toString();
      final settingsScale = getSettingsCubit().state.imageScale;
      ElementConstraints? constraints;
      if (position == null && editorController != null && settingsScale > 0) {
        final scale = calculateImportAssetScale(
          assetWidth: width,
          assetHeight: height,
          viewportWidth: screen.width,
          viewportHeight: screen.height,
          viewportScale:
              editorController!.rendererCubit.state.cameraViewport.scale,
          maxViewportFraction: settingsScale,
        );
        constraints = ElementConstraints.scaled(scaleX: scale, scaleY: scale);
      }
      return ImportResult(
        service: this,
        document: document,
        elements: [
          ImageElement(
            height: height,
            width: width,
            collection: state?.currentCollection ?? '',
            source: dataPath,
            constraints: constraints,
            position: firstPos.toPoint(),
          ),
        ],
        choosePosition: position == null,
      );
    } catch (e, stackTrace) {
      unawaited(_showImportError(e, stackTrace));
    }
    return null;
  }

  @useResult
  Future<ImportResult?> importXopp(
    Uint8List bytes,
    NoteData document, {
    Offset? position,
  }) async {
    try {
      final data = xoppMigrator(bytes);
      return await _importDocument(data, document: document);
    } catch (e, stackTrace) {
      unawaited(_showImportError(e, stackTrace));
    }
    return null;
  }

  @useResult
  Future<ImportResult?> importOneNote(
    Uint8List bytes, {
    required bool isPackage,
    NoteData? document,
    bool advanced = true,
    String? name,
  }) async {
    LoadingDialogHandler? loadingDialog;

    Future<void> showLoading() async {
      if (!context.mounted || loadingDialog != null) return;
      loadingDialog = showLoadingDialog(context);
      await Future<void>.delayed(Duration.zero);
    }

    void hideLoading() {
      loadingDialog?.close();
      loadingDialog = null;
    }

    try {
      await showLoading();
      var manuallyConvertXps = false;
      var skipRemainingXps = false;

      Future<Uint8List?> convertXps(Uint8List data, String fileName) async {
        if (skipRemainingXps) return null;
        if (!manuallyConvertXps) {
          late Object conversionError;
          try {
            return await convertXpsToPdf(data);
          } catch (error) {
            conversionError = error;
          }
          if (!context.mounted) return null;
          final executableMissing =
              conversionError is XpsToPdfNotInstalledException;
          hideLoading();
          final fallback = await showDialog<_OneNoteXpsFallback>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(
                executableMissing
                    ? 'XPS converter not found'
                    : 'Automatic XPS conversion failed',
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  '${executableMissing ? 'The xpstopdf command is not installed or cannot be started.' : 'xpstopdf could not convert “$fileName”.'}\n\n'
                  'OneNote stores printed documents as XPS files. Butterfly '
                  'needs a PDF version to display these printouts.\n\n'
                  'Choose “Convert manually” to:\n'
                  '1. Export the original XPS file.\n'
                  '2. Convert it to PDF with an application of your choice.\n'
                  '3. Select the converted PDF and continue importing.\n\n'
                  'You can also skip every XPS printout and import the rest '
                  'of the notebook.',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(context, _OneNoteXpsFallback.skipAll),
                  child: const Text('Skip all XPS files'),
                ),
                FilledButton(
                  onPressed: () =>
                      Navigator.pop(context, _OneNoteXpsFallback.manual),
                  child: const Text('Convert manually'),
                ),
              ],
            ),
          );
          await showLoading();
          manuallyConvertXps = fallback == _OneNoteXpsFallback.manual;
          if (!manuallyConvertXps) {
            skipRemainingXps = true;
            return null;
          }
        }

        final baseName = p
            .basenameWithoutExtension(fileName)
            .replaceAll(RegExp(r'[^\w.-]'), '_');
        final safeName = baseName.isEmpty ? 'printout' : baseName;
        var exported = false;
        String? message;
        while (context.mounted) {
          hideLoading();
          final action = await showDialog<_OneNoteManualXpsAction>(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: Text('Convert “$fileName” to PDF'),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  '${message == null ? '' : '$message\n\n'}'
                  '${exported ? 'The XPS export has been opened.' : 'Start by exporting the original XPS file.'}\n\n'
                  '1. Save “$safeName.xps” somewhere you can find it.\n'
                  '2. Convert that file to PDF outside Butterfly.\n'
                  '3. Return here and choose “Select converted PDF”.\n\n'
                  'Canceling a file picker returns you to this dialog. '
                  'Skipping this file does not cancel the rest of the '
                  'OneNote import.',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(context, _OneNoteManualXpsAction.skipAll),
                  child: const Text('Skip all XPS files'),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.pop(context, _OneNoteManualXpsAction.skipFile),
                  child: const Text('Skip this file'),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.pop(
                    context,
                    _OneNoteManualXpsAction.exportAgain,
                  ),
                  child: Text(exported ? 'Export XPS again' : 'Export XPS'),
                ),
                FilledButton(
                  onPressed: exported
                      ? () => Navigator.pop(
                          context,
                          _OneNoteManualXpsAction.selectPdf,
                        )
                      : null,
                  child: const Text('Select converted PDF'),
                ),
              ],
            ),
          );
          switch (action) {
            case _OneNoteManualXpsAction.exportAgain:
              await exportFile(
                context: context,
                bytes: data,
                fileName: safeName,
                fileExtension: 'xps',
                mimeType: 'application/oxps',
                uniformTypeIdentifier: 'com.microsoft.xps',
                label: 'Export XPS for manual conversion',
              );
              exported = true;
              message = null;
              continue;
            case _OneNoteManualXpsAction.selectPdf:
              final converted = await SystemFileDialogs.pickFile(
                dialogTitle: 'Select the PDF converted from $fileName',
                extensions: const ['pdf'],
              );
              if (converted == null) {
                message = 'No PDF was selected.';
                continue;
              }
              Uint8List convertedData;
              try {
                convertedData = await converted.readAsBytes();
              } catch (error) {
                message =
                    'Butterfly could not read “${converted.name}”: $error';
                continue;
              }
              if (!isPdfData(convertedData)) {
                message =
                    'The selected file does not appear to be a valid PDF. '
                    'A PDF header was not found in the first 1024 bytes. '
                    'Please choose the converted PDF file.';
                continue;
              }
              await showLoading();
              return convertedData;
            case _OneNoteManualXpsAction.skipFile:
              await showLoading();
              return null;
            case _OneNoteManualXpsAction.skipAll:
            case null:
              skipRemainingXps = true;
              await showLoading();
              return null;
          }
        }
        return null;
      }

      isPackage =
          isPackage ||
          (bytes.length >= 4 &&
              bytes[0] == 0x4D &&
              bytes[1] == 0x53 &&
              bytes[2] == 0x43 &&
              bytes[3] == 0x46);
      final data = await parseOneNoteData(
        bytes,
        name: name?.trim().isNotEmpty == true ? name!.trim() : 'OneNote',
        isPackage: isPackage,
        convertXps: convertXps,
      );
      hideLoading();
      return await _importDocument(
        data,
        document: document,
        advanced: advanced,
      );
    } catch (e, stackTrace) {
      hideLoading();
      await _showImportError(e, stackTrace);
    } finally {
      hideLoading();
    }
    return null;
  }

  @useResult
  Future<ImportResult?> importSvg(
    Uint8List bytes,
    NoteData document, {
    Offset? position,
  }) async {
    try {
      final screen = MediaQuery.sizeOf(context);
      final firstPos = position ?? Offset.zero;
      final contentString = normalizeSvgBytes(bytes);
      var info = await vg.loadPicture(SvgStringLoader(contentString), null);
      try {
        final size = info.size;
        var height = size.height, width = size.width;
        if (!height.isFinite) height = 0;
        if (!width.isFinite) width = 0;
        final state = _getState();
        String dataPath;
        if (state != null) {
          dataPath = Uri.dataFromBytes(
            bytes,
            mimeType: 'image/svg+xml',
          ).toString();
        } else {
          dataPath = UriData.fromBytes(
            bytes,
            mimeType: 'image/svg+xml',
          ).toString();
        }
        final settingsScale = getSettingsCubit().state.imageScale;
        ElementConstraints? constraints;
        if (position == null && editorController != null && settingsScale > 0) {
          final scale = calculateImportAssetScale(
            assetWidth: width,
            assetHeight: height,
            viewportWidth: screen.width,
            viewportHeight: screen.height,
            viewportScale:
                editorController!.rendererCubit.state.cameraViewport.scale,
            maxViewportFraction: settingsScale,
          );
          constraints = ElementConstraints.scaled(scaleX: scale, scaleY: scale);
        }
        return ImportResult(
          service: this,
          document: document,
          elements: [
            SvgElement(
              width: width,
              height: height,
              source: dataPath,
              constraints: constraints,
              position: firstPos.toPoint(),
            ),
          ],
          choosePosition: position == null,
        );
      } finally {
        info.picture.dispose();
      }
    } catch (e, stackTrace) {
      unawaited(_showImportError(e, stackTrace));
    }
    return null;
  }

  @useResult
  Future<ImportResult?> importText(
    Uint8List bytes,
    NoteData document, {
    Offset? position,
    required bool isMarkdown,
  }) async {
    try {
      final firstPos = position ?? Offset.zero;
      String contentString;
      try {
        contentString = utf8.decode(bytes);
      } on FormatException {
        contentString = String.fromCharCodes(bytes);
      }
      final state = _getState();
      final background =
          state?.page.backgrounds.firstOrNull?.defaultColor ?? SRGBColor.white;
      final foreground = background.toColor().isDark()
          ? SRGBColor.white
          : SRGBColor.black;
      final styleSheet = await findStyleSheet();
      return ImportResult(
        service: this,
        document: document,
        elements: [
          isMarkdown
              ? MarkdownElement(
                  position: firstPos.toPoint(),
                  text: contentString,
                  foreground: foreground,
                  styleSheet: styleSheet,
                )
              : TextElement(
                  position: firstPos.toPoint(),
                  area: text.TextArea(
                    paragraph: text.TextParagraph(
                      textSpans: [text.TextSpan(text: contentString)],
                    ),
                  ),
                  styleSheet: styleSheet,
                  foreground: foreground,
                ),
        ],
        choosePosition: position == null,
      );
    } catch (e, stackTrace) {
      unawaited(_showImportError(e, stackTrace));
    }
    return null;
  }

  @useResult
  Future<ImportResult?> importPdf(
    Uint8List bytes,
    NoteData document, {
    Offset? position,
    String? name,
    bool advanced = true,
  }) async {
    LoadingDialogHandler? dialog;
    PdfDocument? pdfDocument;
    final images = <ui.Image>[];
    try {
      if (!context.mounted) return null;
      dialog = showLoadingDialog(context);
      final firstPos = position ?? Offset.zero;
      final localizations = AppLocalizations.of(context);
      pdfDocument = await PdfDocument.openData(bytes);
      final elements = pdfDocument.pages;
      if (!context.mounted) return null;
      List<int> pages = .generate(elements.length, (index) => index);
      bool spreadToPages = getSettingsCubit().state.spreadPages,
          createAreas = true,
          createExportPreset = true,
          invert = false;
      var importScale = 1.0;
      SRGBColor background = BasicColors.whiteTransparent;
      if (advanced) {
        for (int i = 0; i < elements.length; i++) {
          final raster = elements[i];
          dialog?.setProgress(i / elements.length);
          // Selection only needs thumbnails, not full-resolution page images.
          final scale = min(1.0, 512 / max(raster.width, raster.height));
          final width = max(1, (raster.width * scale).round());
          final height = max(1, (raster.height * scale).round());
          final pdfImage = await raster.render(
            width: width,
            height: height,
            fullWidth: width.toDouble(),
            fullHeight: height.toDouble(),
          );
          if (pdfImage == null) {
            throw StateError('Failed to render PDF page ${i + 1}');
          }
          try {
            images.add(await pdfImage.createImage());
          } finally {
            pdfImage.dispose();
          }
          if (!context.mounted) return null;
        }
        dialog?.close();
        dialog = null;
        final callback = await showDialog<PageDialogCallback>(
          context: context,
          builder: (context) => ImportPagesDialog(pages: images, name: name),
        );
        if (callback == null || !context.mounted) return null;
        pages = callback.pages;
        spreadToPages = callback.spreadToPages;
        createAreas = callback.createAreas;
        createExportPreset = callback.createExportPreset;
        invert = callback.invert;
        background = callback.background;
        name = callback.name;
        importScale = callback.scale;
      }
      String getPageName(int index) {
        if (name?.isEmpty ?? true) return localizations.pageIndex(index + 1);
        return '$name ${index + 1}';
      }

      dialog ??= showLoadingDialog(context);
      final selectedElements = <PdfElement>[];
      final areas = <Area>[];
      final documentPages = <(String?, DocumentPage)>[];
      final exportPresetAreas = <AreaPreset>[];
      var y = firstPos.dy;
      var current = 0;
      final state = bloc?.state;
      final backgrounds = state is DocumentLoadSuccess
          ? state.page.backgrounds
          : (document.getFirstPage() ?? DocumentDefaults.createPage())
                .backgrounds;
      final pdfSource = spreadToPages
          ? document.importPdf(bytes).$2
          : '$kAssetScheme://${createUniqueId()}';

      for (var i = 0; i < pages.length; i++) {
        var raster = elements[pages[i]];
        try {
          await Future.delayed(const Duration(milliseconds: 1));
          dialog?.setProgress(current / pages.length);
          current++;
          final height = pdfPointsToCanvasUnits(raster.height) * importScale;
          final width = pdfPointsToCanvasUnits(raster.width) * importScale;
          final pageName = getPageName(i);
          final element = PdfElement(
            height: height,
            width: width,
            source: pdfSource,
            page: pages[i],
            position: Point(firstPos.dx, y),
            invert: invert,
            background: background,
          );
          final area = Area(
            height: height,
            width: width,
            position: Point(firstPos.dx, y),
            name: pageName,
          );
          if (spreadToPages) {
            documentPages.add((
              pageName,
              DocumentPage(
                layers: [
                  DocumentLayer(content: [element], id: createUniqueId()),
                ],
                areas: [if (createAreas) area],
                backgrounds: backgrounds,
              ),
            ));
          } else {
            selectedElements.add(element);
            if (createAreas) areas.add(area);
            y += height;
          }
          // Without a named area, store the PDF bounds in the preset itself.
          exportPresetAreas.add(
            AreaPreset(
              name: pageName,
              page: spreadToPages ? pageName : '',
              area: createAreas ? null : area,
            ),
          );
        } catch (e, stackTrace) {
          showDialog(
            context: context,
            builder: (context) => UnknownImportConfirmationDialog(
              message: e.toString(),
              stackTrace: stackTrace,
            ),
          );
        }
      }
      dialog?.close();
      return ImportResult(
        service: this,
        document: document,
        elements: selectedElements,
        pages: documentPages,
        areas: spreadToPages ? [] : areas,
        choosePosition: position == null,
        assets: {pdfSource: bytes},
        exportPresets: [
          if (exportPresetAreas.isNotEmpty && createExportPreset)
            ExportPreset(
              name: (name?.isEmpty ?? true) ? localizations.pdf : name!,
              areas: exportPresetAreas,
            ),
        ],
      );
    } catch (e, stackTrace) {
      dialog?.close();
      dialog = null;
      if (!context.mounted) return null;
      await _showImportError(e, stackTrace);
    } finally {
      dialog?.close();
      for (final image in images) {
        image.dispose();
      }
      await pdfDocument?.dispose();
    }
    return null;
  }

  Future<void> export() async {
    final bloc = this.bloc;
    final state = bloc?.state;
    if (state is! DocumentLoadSuccess) return;
    final fileType = bloc?.editorController.saveCubit.state.location.fileType;
    final editorController = bloc!.editorController;
    final viewport = editorController.rendererCubit.state.cameraViewport;
    switch (fileType) {
      case .note:
      case .textNote:
        exportData(context, await state.saveData());
        break;
      case .image:
        return showExportDialog(
          context,
          bloc: bloc,
          options: ImageExportOptions(
            height: viewport.height?.toDouble() ?? 1000.0,
            width: viewport.width?.toDouble() ?? 1000.0,
            scale: viewport.scale,
            x: viewport.x,
            y: viewport.y,
          ),
        );
      case .pdf:
        return showExportDialog(
          context,
          bloc: bloc,
          format: .pdf,
          areas: state.page.areas
              .map((e) => AreaPreset(name: e.name, area: e))
              .toList(),
        );
      case .svg:
        return showExportDialog(
          context,
          bloc: bloc,
          options: SvgExportOptions(
            width: (viewport.width ?? 1000) / viewport.scale,
            height: (viewport.height ?? 1000) / viewport.scale,
            x: viewport.x,
            y: viewport.y,
          ),
        );
      default:
        return;
    }
  }

  Future<bool> importArchive(
    Uint8List bytes, {
    DocumentFileSystem? fileSystem,
  }) async {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } on ArchiveException catch (error, stackTrace) {
      unawaited(_showImportError(error, stackTrace));
      return false;
    }
    final data = NoteData.fromArchive(archive);
    if (data.isValid) {
      fileSystem ??= getDocumentSystem();
      var document = await (await importBfly(bytes))?.export();
      if (document != null) {
        document = addConnectionPasswordToNoteData(
          fileSystem.storage,
          document,
        );
        await fileSystem.createFile(
          p.join(path ?? '', '${sanitizeExportFileName(document.name)}.bfly'),
          document.toFile(),
        );
      }
      return document != null;
    }
    return _importArchive(archive, bytes, fileSystem: fileSystem);
  }

  Future<T?> _promptForPassword<T extends Object>({
    required String title,
    required String retryTitle,
    required T Function(String password) unlock,
  }) async {
    var retry = false;
    while (context.mounted) {
      final password = await showDialog<String>(
        context: context,
        builder: (context) {
          final strings = AppLocalizations.of(context);
          return NameDialog(
            title: retry ? retryTitle : title,
            hint: strings.password,
            button: strings.open,
            obscureText: true,
          );
        },
      );
      if (password == null || !context.mounted) return null;
      try {
        return unlock(password);
      } on ArchivePasswordException {
        retry = true;
      }
    }
    return null;
  }

  Future<bool> _importArchive(
    Archive archive,
    Uint8List archiveBytes, {
    DocumentFileSystem? fileSystem,
  }) async {
    try {
      fileSystem ??= getDocumentSystem();
      final files = archive
          .where(
            (file) =>
                file.isFile &&
                (AssetFileTypeHelper.fromFileExtension(
                      p.posix.extension(file.name),
                    )?.isNote() ??
                    false),
          )
          .toList();
      if (files.isEmpty) return false;
      // Validate the complete batch before importing any documents. ZIP paths
      // must remain relative on every platform, including Windows.
      for (final file in files) {
        final name = file.name.replaceAll('\\', '/');
        if (file.isSymbolicLink ||
            name.contains('\u0000') ||
            p.posix.isAbsolute(name) ||
            name.contains(':') ||
            name.split('/').contains('..')) {
          throw FormatException('Unsafe archive entry', file.name);
        }
        // Unsupported methods otherwise fail lazily, after earlier writes.
        if (file.rawContent case ZipFile(unsupportedMethod: final method?)) {
          throw ArchiveUnsupportedException(
            'Unsupported ZIP compression method $method for ${file.name}',
          );
        }
      }
      final encrypted = files.where((file) {
        final zip = file.rawContent;
        return zip is ZipFile && (zip.flags & 1) != 0;
      }).toList();
      if (encrypted.isNotEmpty) {
        final strings = AppLocalizations.of(context);
        final unlocked = await _promptForPassword(
          title: strings.encryptedArchive,
          retryTitle: strings.incorrectArchivePassword,
          unlock: (password) {
            final archive = ZipDecoder().decodeBytes(
              archiveBytes,
              password: password,
            );
            // ZIP decryption is lazy. Check all protected notes before any writes,
            // including when the archive starts with an unencrypted note.
            for (final file in encrypted) {
              archive.findFile(file.name)!.readBytes();
            }
            return archive;
          },
        );
        if (unlocked == null) {
          _handled();
          return false;
        }
        archive = unlocked;
      }
      for (final file in files) {
        final bytes = archive.findFile(file.name)!.readBytes();
        if (bytes == null) continue;
        final result = await importBfly(
          bytes,
          advanced: false,
          preserveEncrypted: true,
        );
        if (result != null) {
          // A whole-file restore must preserve the original encoding and
          // unknown fields. The destination applies connection encryption.
          await fileSystem.createFile(
            p.join(path ?? '', file.name.replaceAll('\\', '/')),
            NoteFile(bytes),
          );
        }
      }
      return true;
    } catch (e, stackTrace) {
      unawaited(_showImportError(e, stackTrace));
      return false;
    }
  }
}
