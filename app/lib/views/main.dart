import 'dart:async';
import 'dart:ui';

import 'package:butterfly/api/device_memory.dart';
import 'package:butterfly/actions/shortcuts.dart';
import 'package:butterfly/api/close.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/api/swamp.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/editor_session.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/dialogs/collaboration/swamp_token.dart';
import 'package:butterfly/embed/embedding.dart';
import 'package:butterfly/embed/view_state.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/document_state.dart';
import 'package:butterfly/services/display_calibration.dart';
import 'package:butterfly/services/export.dart';
import 'package:butterfly/services/font.dart';
import 'package:butterfly/services/import.dart';
import 'package:butterfly/services/network.dart';
import 'package:butterfly/views/app_bar.dart';
import 'package:butterfly/views/navigator/view.dart';
import 'package:butterfly/views/toolbar/view.dart';
import 'package:butterfly/views/edit.dart';
import 'package:butterfly/views/error.dart';
import 'package:butterfly/views/property.dart';
import 'package:butterfly/widgets/document_page_preview.dart';
import 'package:butterfly/widgets/global_shortcuts.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:lw_sysapi/lw_sysapi.dart' show isBrowserPasteShortcut;
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:swamp_api/connection.dart' show SwampAuthenticationException;

import '../actions/color_palette.dart';
import '../models/viewport.dart';
import '../services/asset.dart';
import '../api/changes.dart';
import 'floating_style.dart';
import 'pen_only_toggle.dart';
import 'view.dart';
import 'zoom.dart';

class ProjectPage extends StatefulWidget {
  // Route exit callbacks run above the page, outside its widget context.
  static final Map<(GoRouter, LocalKey), FutureOr<bool> Function()>
  _exitChecks = {};

  static FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      _exitChecks[(GoRouter.of(context), state.pageKey)]?.call() ?? true;

  final bool absolute;
  final bool isNewDocument;
  final AssetLocation? location;
  final String? initialDirectory;
  final Embedding? embedding;
  final String type;
  final Object? data;
  final String? uri;
  final CollaborationSettings? collaborationSettings;

  const ProjectPage({
    super.key,
    this.location,
    this.initialDirectory,
    this.embedding,
    this.type = '',
    this.data,
    this.uri,
    this.collaborationSettings,
    this.absolute = false,
    this.isNewDocument = false,
  });

  @override
  _ProjectPageState createState() => _ProjectPageState();
}

class _ProjectDocumentRuntime {
  final DocumentBloc bloc;
  final TransformCubit transformCubit;
  final EditorSessionCubit? editorSessionCubit;
  final EditorController editorController;
  final ImportService? importService;
  final ExportService? exportService;
  final Embedding? embedding;
  var _closed = false;

  _ProjectDocumentRuntime({
    required this.bloc,
    required this.transformCubit,
    this.editorSessionCubit,
    required this.editorController,
    this.importService,
    this.exportService,
    this.embedding,
  });

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    clearDocumentPagePreviewCache(bloc);
    try {
      await bloc.captureAutomaticThumbnail();
    } catch (error, stackTrace) {
      debugPrint('Could not update automatic thumbnail: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
    // Route changes can finish before the automatic thumbnail is saved.
    if (embedding == null && bloc.state is DocumentLoadSuccess) {
      bloc.state.fileSystem.notifyDocumentClosed();
    }
    embedding?.handler?.unregister();
    if (!bloc.isClosed) {
      await bloc.close();
    }
    if (editorSessionCubit != null && !editorSessionCubit!.isClosed) {
      await editorSessionCubit!.close();
    }
  }
}

class _ProjectPageState extends State<ProjectPage> with WidgetsBindingObserver {
  _ProjectDocumentRuntime? _runtime;
  (GoRouter, LocalKey)? _exitKey;
  Future<bool>? _exitConfirmation;
  bool _saveFailureVisible = false;
  final SearchController _searchController = .new();
  late final CloseSubscription _closeSubscription;
  late final WindowCubit _windowCubit;
  late final bool _openedInFullScreen;
  final GlobalKey<MainViewViewportState> _viewportKey = GlobalKey();
  int _loadGeneration = 0;
  int _calibrationGeneration = 0;

  @override
  void initState() {
    super.initState();
    _windowCubit = context.read<WindowCubit>();
    _openedInFullScreen = _windowCubit.state.fullScreen;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    _closeSubscription = onPreventClose(context, _preventClose);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_exitKey == null) _registerExitCheck();
    _refreshDisplayCalibration();
  }

  void _registerExitCheck() {
    if (widget.embedding != null) return;
    final settings = ModalRoute.of(context)?.settings;
    final key = settings is Page ? settings.key : null;
    if (key == null) return;
    final exitKey = (GoRouter.of(context), key);
    _exitKey = exitKey;
    ProjectPage._exitChecks[exitKey] = _confirmExit;
  }

  void _refreshDisplayCalibration() => unawaited(_updateDisplayCalibration());

  Future<void> _updateDisplayCalibration() async {
    final runtime = _runtime;
    final generation = ++_calibrationGeneration;
    if (runtime == null ||
        !mounted ||
        !context.read<SettingsCubit>().state.hasFlag('calibratedZoom')) {
      return;
    }
    final profile = await readDisplayCalibrationProfile(context);
    if (mounted &&
        identical(runtime, _runtime) &&
        !runtime.transformCubit.isClosed &&
        generation == _calibrationGeneration) {
      runtime.editorController.viewCubit.setDisplayCalibration(profile);
    }
  }

  @override
  void didChangeMetrics() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshDisplayCalibration();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshDisplayCalibration();
  }

  @override
  void didUpdateWidget(ProjectPage oldWidget) {
    if (oldWidget.location != widget.location ||
        oldWidget.initialDirectory != widget.initialDirectory ||
        oldWidget.absolute != widget.absolute ||
        oldWidget.isNewDocument != widget.isNewDocument ||
        oldWidget.type != widget.type ||
        !identical(oldWidget.data, widget.data) ||
        oldWidget.uri != widget.uri) {
      unawaited(_reloadDocumentState());
    }
    super.didUpdateWidget(oldWidget);
  }

  Future<void> _reloadDocumentState() async {
    await _disposeDocumentState();
    if (mounted) {
      unawaited(_load());
    }
  }

  Future<void> _disposeDocumentState() async {
    _loadGeneration++;
    final runtime = _runtime;
    _runtime = null;
    await runtime?.close();
  }

  Future<void> _load() async {
    final loadGeneration = ++_loadGeneration;
    bool isCurrentLoad() => mounted && loadGeneration == _loadGeneration;
    final settingsCubit = context.read<SettingsCubit>();
    final fileSystem = context.read<ButterflyFileSystem>();
    final absolute = widget.absolute || (widget.location?.absolute ?? false);
    var location = widget.location?.copyWith(absolute: absolute);
    var initialDirectory = widget.initialDirectory;
    final remote = settingsCubit.getRemote(location?.remote);
    final documentSystem = fileSystem.buildDocumentSystem(remote);
    final embedding = widget.embedding;

    if (embedding != null) {
      var language = embedding.language;
      if (language == 'system') {
        language = '';
      }
      if (language != 'user') {
        settingsCubit.changeLocaleTemporarily(language);
      }
    }
    final networkingService = NetworkingService(
      settingsCubit: settingsCubit,
      initialSettings: widget.collaborationSettings,
    );
    final pendingRenderers = <Renderer>[];
    final pendingBackgrounds = <Renderer>[];
    AssetService? pendingAssetService;
    TransformCubit? pendingTransformCubit;
    var runtimeCommitted = false;
    var swampTokenStorageFailed = false;

    Future<void> disposePendingRuntime({
      bool closeNetworkingService = true,
    }) async {
      if (runtimeCommitted) {
        return;
      }
      final transformCubit = pendingTransformCubit;
      if (transformCubit != null && !transformCubit.isClosed) {
        await transformCubit.close();
      }
      pendingTransformCubit = null;
      final assetService = pendingAssetService;
      pendingAssetService = null;
      if (assetService != null) {
        await assetService.dispose();
      }
      for (final renderer in pendingRenderers) {
        renderer.dispose();
      }
      pendingRenderers.clear();
      for (final renderer in pendingBackgrounds) {
        renderer.dispose();
      }
      pendingBackgrounds.clear();
      if (closeNetworkingService && !networkingService.isClosed) {
        await networkingService.close();
      }
    }

    Future<void> cancelLoad() async {
      await disposePendingRuntime();
      if (mounted) context.go('/');
    }

    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    try {
      if (!absolute && (location?.isRemote ?? false) && remote == null) {
        throw StateError(
          'Storage connection "${location!.remote}" is unavailable',
        );
      }
      var importHandled = false;
      final globalImportService = ImportService(
        context,
        onImportHandled: () => importHandled = true,
        rethrowImportErrors: true,
        storage: remote,
        useDefaultStorage: false,
      );
      final fileType = location?.fileType;
      NoteData? document;
      final embedData =
          widget.embedding == null || widget.data is! EmbedDocumentData
          ? null
          : widget.data as EmbedDocumentData;
      var data = embedData?.data ?? widget.data;
      Uint8List? loadedDocumentBytes;
      final uri = Uri.tryParse(widget.uri ?? '');
      var type = widget.type.isEmpty ? (fileType?.name ?? '') : widget.type;
      if (widget.uri != null && uri != null) {
        final connectionTechnology = ConnectionTechnology.values.byNameOrNull(
          type,
        );
        try {
          data = await networkingService.createClient(
            uri,
            connectionTechnology,
          );
        } on SwampAuthenticationException {
          final savedToken = await swampTokenStorage.join.read(uri);
          if (!isCurrentLoad()) rethrow;
          final token = await showSwampJoinTokenDialog(
            context,
            savedToken: savedToken,
          );
          if (!isCurrentLoad()) rethrow;
          if (token == null) {
            final router = GoRouter.of(context);
            if (router.canPop()) {
              router.pop();
            } else {
              router.goNamed('home');
            }
            await disposePendingRuntime();
            return;
          }
          data = await networkingService.createSwampClient(
            uri,
            accessToken: token.value,
          );
          if (isCurrentLoad()) {
            swampTokenStorageFailed = !await swampTokenStorage.join.save(
              uri,
              token,
            );
          }
        }
        type = '';
      }
      final name = absolute ? location!.fileNameWithoutExtension : '';
      NoteData? defaultDocument;
      final defaultTemplate = settingsCubit.state.defaultTemplate;
      if (embedding == null) {
        final template = await fileSystem.buildTemplateSystem().getDefaultFile(
          defaultTemplate,
        );
        if (template != null && mounted) {
          defaultDocument = template.createDocument(
            name: name,
            createdAt: DateTime.now(),
          );
        }
      }
      String? loadError;
      if (data == null && location != null && location.path.isNotEmpty) {
        if (absolute) {
          data = await documentSystem.loadAbsolute(location.path);
        } else {
          final asset = await documentSystem.getAsset(location.path);
          if (!isCurrentLoad()) {
            await disposePendingRuntime();
            return;
          }
          if (asset is FileSystemFile<NoteFile>) {
            data = asset;
          } else if (asset == null && (fileType?.isNote() ?? false)) {
            loadError = AppLocalizations.of(context)
                .noteNotFound(location.path);
          }
        }
      }
      defaultDocument ??= data == null
          ? DocumentDefaults.createDocument(name: name)
          : ImportService.createImportDocument(type, name: name);
      defaultDocument = addConnectionPasswordToNoteData(
        remote,
        defaultDocument,
      );
      if (data != null) {
        if (data is Uint8List) {
          loadedDocumentBytes = data;
        } else if (data is NoteFile) {
          loadedDocumentBytes = data.data;
        } else if (data is FileSystemFile<NoteFile>) {
          loadedDocumentBytes = data.data?.data;
        }
        final result = await globalImportService.load(
          type: type,
          data: data,
          document: defaultDocument,
        );
        document = await result?.export();
      }
      if (document != null) {
        document = await checkFileChanges(context, document);
        if (!isCurrentLoad()) {
          await disposePendingRuntime();
          return;
        }
        if (document == null) {
          await cancelLoad();
          return;
        }
      }
      if (!isCurrentLoad()) {
        await disposePendingRuntime();
        return;
      }
      if (data != null && document == null) {
        if (importHandled) {
          await cancelLoad();
          return;
        }
        loadError = AppLocalizations.of(context).errorWhileImportingContent;
      }
      if (loadError != null) {
        final transformCubit = TransformCubit(pixelRatio);
        final editorController = EditorController(
          settingsCubit,
          transformCubit,
          CameraViewport.unbaked(),
          networkingService: networkingService,
        );
        final bloc = DocumentBloc.error(
          fileSystem,
          editorController,
          _windowCubit,
          loadError,
        );
        setState(() {
          _runtime = _ProjectDocumentRuntime(
            bloc: bloc,
            transformCubit: transformCubit,
            editorController: editorController,
            importService: ImportService(context, bloc: bloc),
            exportService: ExportService(context, bloc),
            embedding: embedding,
          );
        });
        runtimeCommitted = true;
        return;
      }
      var documentOpened = document != null;
      if (!documentOpened && !absolute) {
        location = null;
      }
      if (!isCurrentLoad()) {
        await disposePendingRuntime();
        return;
      }
      if (document == null) {
        if (embedding != null) {
          document = defaultDocument;
        } else {
          final template =
              await fileSystem
                  .buildTemplateSystem(remote)
                  .getDefaultFile(defaultTemplate) ??
              await DocumentDefaults.createTemplate();
          document = template.createDocument(
            name: name,
            createdAt: DateTime.now(),
          );
          initialDirectory ??= template.getMetadata()?.directory;
        }
      }
      await context.read<FontService>().loadFonts(document);
      if (!isCurrentLoad()) {
        await disposePendingRuntime();
        return;
      }
      location ??= embedding?.location;
      location ??= AssetLocation(
        path: embedding?.fileName ?? widget.location?.path ?? '',
        remote: remote?.identifier ?? '',
      );
      if (!absolute &&
          embedding == null &&
          !location.isEmpty &&
          (!documentOpened || !(location.fileType?.isNote() ?? false))) {
        initialDirectory = documentOpened ? location.parent : location.path;
        location = location.copyWith(path: '');
      }
      final persistDocumentState = embedding == null;
      final pathKey = persistDocumentState
          ? documentStatePathKeyOrNull(
              location,
              remoteStorage: remote is RemoteStorage,
            )
          : null;
      final contentHash = !persistDocumentState || loadedDocumentBytes == null
          ? null
          : documentStateContentHash(loadedDocumentBytes);
      final documentStateService = DocumentStateService(
        fileSystem.buildDocumentStateSystem(remote),
        settingsProvider: () => settingsCubit.state.documentStatePersistence,
      );
      final restoredSession = await documentStateService.load(
        contentHash: contentHash,
        pathKey: pathKey,
        allowContentHash: loadedDocumentBytes != null,
      );
      final fallbackPageName = document.getPages(true).firstOrNull;
      final restoredPageName = restoredSession?.pageName;
      final pageName =
          restoredPageName != null &&
              document.getPages(true).contains(restoredPageName)
          ? restoredPageName
          : fallbackPageName;
      final page =
          document.getPage(pageName ?? '') ?? DocumentDefaults.createPage();
      final initialSession = EditorSessionCubit.buildInitial(
        restored: restoredSession,
        document: document,
        page: page,
        fallbackPageName: pageName,
        fallbackLocks:
            settingsCubit.state.documentStatePersistence.defaultLocks,
        pathKey: pathKey,
        contentHash: contentHash,
        isCreating:
            ((widget.isNewDocument || !documentOpened) &&
            embedding == null &&
            !absolute),
      );
      final renderers = page.layers
          .expand(
            (layer) => layer.content.map(
              (element) => Renderer.fromInstance(element, layer.id),
            ),
          )
          .toList();
      final assetService = AssetService(
        maxImageCacheBytes: DeviceMemory.imageCacheBytes(
          settingsCubit.state.imageCacheSizeMiB,
        ),
      );
      final transformCubit = TransformCubit(
        pixelRatio,
        settings: settingsCubit,
      );
      transformCubit.teleport(
        Offset(
          initialSession.camera.positionX,
          initialSession.camera.positionY,
        ),
        initialSession.camera.zoom,
        initialSession.camera.rotation,
      );
      final editorSessionCubit = EditorSessionCubit(
        service: documentStateService,
        transformCubit: transformCubit,
        initialState: initialSession,
        pathKey: pathKey,
        contentHash: contentHash,
      );
      pendingAssetService = assetService;
      pendingTransformCubit = transformCubit;
      pendingRenderers.addAll(renderers);
      await Future.wait(
        renderers.map(
          (e) async =>
              await e.setup(transformCubit, document!, assetService, page),
        ),
      );
      if (!isCurrentLoad()) {
        await disposePendingRuntime();
        return;
      }
      final backgrounds = page.backgrounds.map(Renderer.fromInstance).toList();
      pendingBackgrounds.addAll(backgrounds);
      await Future.wait(
        backgrounds.map(
          (e) async => e.setup(transformCubit, document!, assetService, page),
        ),
      );
      if (!isCurrentLoad()) {
        await disposePendingRuntime();
        return;
      }
      if (restoredSession == null) {
        transformCubit.teleportToWaypoint(page.getOriginWaypoint());
      }
      embedData?.viewState?.apply(transformCubit);
      final editorController = EditorController(
        settingsCubit,
        transformCubit,
        CameraViewport.unbaked(
          backgrounds: backgrounds,
          unbakedElements: renderers,
          visibleElements: renderers,
          visibleUnbakedElements: renderers,
        ),
        embedding: embedding,
        networkingService: networkingService,
        editorSessionCubit: editorSessionCubit,
        onSaveFailed: () {
          if (!isCurrentLoad() || _saveFailureVisible) return;
          _saveFailureVisible = true;
          ScaffoldMessenger.of(context)
              .showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context).noteSaveFailed),
                ),
              )
              .closed
              .whenComplete(() => _saveFailureVisible = false);
        },
        initialDirectory: initialDirectory,
        absolute: absolute && !(location.fileType?.isNote() ?? false),
      );
      final bloc = DocumentBloc(
        fileSystem,
        editorController,
        _windowCubit,
        document,
        location,
        assetService,
        page,
        pageName,
        false,
        initialSession.layers.currentLayer.isEmpty
            ? null
            : initialSession.layers.currentLayer,
        initialSession.layers.currentCollection,
        initialSession.layers.invisibleLayers,
        remote,
      );
      final isImportedDocument =
          documentOpened && !(location.fileType?.isNote() ?? false);
      if (!absolute && isImportedDocument) {
        editorController.saveCubit.setSaveState(saved: SaveState.unsaved);
      }
      networkingService.setup(bloc);
      setState(() {
        _runtime = _ProjectDocumentRuntime(
          bloc: bloc,
          transformCubit: transformCubit,
          editorSessionCubit: editorSessionCubit,
          editorController: editorController,
          importService: ImportService(context, bloc: bloc),
          exportService: ExportService(context, bloc),
          embedding: embedding,
        );
      });
      embedding?.handler?.register(context, bloc);
      runtimeCommitted = true;
      pendingAssetService = null;
      pendingTransformCubit = null;
      pendingRenderers.clear();
      pendingBackgrounds.clear();
    } catch (e, stackTrace) {
      if (kDebugMode) {
        print(e);
      }
      if (!isCurrentLoad()) {
        await disposePendingRuntime();
        return;
      }
      await disposePendingRuntime(closeNetworkingService: false);
      final transformCubit = TransformCubit(pixelRatio);
      final editorController = EditorController(
        settingsCubit,
        transformCubit,
        CameraViewport.unbaked(),
        networkingService: networkingService,
      );
      final bloc = DocumentBloc.error(
        fileSystem,
        editorController,
        _windowCubit,
        e.toString(),
        stackTrace,
      );
      setState(() {
        _runtime = _ProjectDocumentRuntime(
          bloc: bloc,
          transformCubit: transformCubit,
          editorSessionCubit: null,
          editorController: editorController,
          embedding: embedding,
        );
      });
      runtimeCommitted = true;
    }
    _refreshDisplayCalibration();
    WidgetsBinding.instance.scheduleFrameCallback((_) async {
      if (!isCurrentLoad()) return;
      _runtime?.bloc.load();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isCurrentLoad()) {
          _runtime?.editorController.focusNode.requestFocus();
          if (swampTokenStorageFailed) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context).swampTokenStorageFailed,
                ),
              ),
            );
          }
        }
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final exitKey = _exitKey;
    if (ProjectPage._exitChecks[exitKey] == _confirmExit) {
      ProjectPage._exitChecks.remove(exitKey);
    }
    _closeSubscription.dispose();
    if (!_openedInFullScreen &&
        !_windowCubit.isClosed &&
        _windowCubit.state.fullScreen) {
      unawaited(_windowCubit.changeFullScreen(false));
    }
    unawaited(_disposeDocumentState());
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.select<SettingsCubit, bool>(
      (cubit) => cubit.state.hasFlag('calibratedZoom'),
    );
    final runtime = _runtime;
    if (runtime == null) {
      return const Material(child: Center(child: CircularProgressIndicator()));
    }
    final padding = MediaQuery.paddingOf(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: runtime.bloc),
        BlocListener<SettingsCubit, ButterflySettings>(
          listenWhen: (previous, current) =>
              previous.imageCacheSizeMiB != current.imageCacheSizeMiB,
          listener: (context, settings) => runtime.bloc.state.assetService
              ?.setImageCacheSizeMiB(settings.imageCacheSizeMiB),
        ),
        BlocProvider.value(value: runtime.transformCubit),
        if (runtime.editorSessionCubit != null)
          BlocProvider.value(value: runtime.editorSessionCubit!),
        BlocProvider.value(value: runtime.editorController.rendererCubit),
        BlocProvider.value(value: runtime.editorController.toolCubit),
        BlocProvider.value(value: runtime.editorController.inputCubit),
        BlocProvider.value(value: runtime.editorController.saveCubit),
        BlocProvider.value(value: runtime.editorController.viewCubit),
      ],
      child: BlocBuilder<DocumentBloc, DocumentState>(
        buildWhen: (previous, current) =>
            previous.runtimeType != current.runtimeType,
        builder: (context, state) {
          if (state is DocumentLoadFailure) {
            return ErrorPage(
              message: state.message,
              stackTrace: state.stackTrace,
            );
          }
          return MultiRepositoryProvider(
            providers: [
              RepositoryProvider.value(value: runtime.editorController),
              RepositoryProvider.value(value: runtime.importService!),
              RepositoryProvider.value(value: runtime.exportService!),
            ],
            child: GestureDetector(
              onTap: () {
                FocusScopeNode currentFocus = FocusScope.of(context);
                if (!currentFocus.hasPrimaryFocus &&
                    currentFocus.focusedChild != null) {
                  FocusManager.instance.primaryFocus?.unfocus();
                }
              },
              child: BlocSelector<WindowCubit, WindowState, bool>(
                selector: (state) => state.fullScreen,
                builder: (context, fullScreen) =>
                    BlocSelector<EditorInputCubit, EditorInputState, HideState>(
                      selector: (state) => state.hideUi,
                      builder: (context, hideUi) =>
                          BlocSelector<
                            DocumentSaveCubit,
                            DocumentSaveState,
                            ({bool editable, bool fullScreen, bool inView})
                          >(
                            selector: (state) => (
                              editable: state.embedding?.editable != false,
                              fullScreen: state.fullScreen,
                              inView: state.embedding?.isInternal ?? false,
                            ),
                            builder: (context, saveState) =>
                                BlocSelector<
                                  SettingsCubit,
                                  ButterflySettings,
                                  ({
                                    bool isInline,
                                    ToolbarSize toolbarSize,
                                    bool floatingEditor,
                                  })
                                >(
                                  selector: (state) => (
                                    isInline: state.isInline,
                                    toolbarSize: state.toolbarSize,
                                    floatingEditor: state.hasFlag(
                                      'floatingEditor',
                                    ),
                                  ),
                                  builder: (context, settings) {
                                    final actions = _buildActions(context);
                                    final floatingEditor =
                                        settings.floatingEditor &&
                                        MediaQuery.sizeOf(context).width >=
                                            LeapBreakpoints.expanded;
                                    final body = _MainBody(
                                      viewportKey: _viewportKey,
                                    );

                                    return ListenableBuilder(
                                      listenable: keybinder,
                                      builder: (context, child) {
                                        return Actions(
                                          actions: actions,
                                          child: GlobalShortcuts(
                                            shortcuts: _buildShortcuts(
                                              runtime.editorController,
                                            ),
                                            child: child!,
                                          ),
                                        );
                                      },
                                      child: ClipRect(
                                        child: Focus(
                                          focusNode: runtime
                                              .editorController
                                              .focusNode,
                                          autofocus: true,
                                          skipTraversal: true,
                                          onFocusChange: (_) => false,
                                          child: Scaffold(
                                            extendBodyBehindAppBar:
                                                floatingEditor,
                                            appBar:
                                                state is DocumentPresentationState ||
                                                    fullScreen ||
                                                    saveState.fullScreen ||
                                                    hideUi != .visible
                                                ? null
                                                : PadAppBar(
                                                    viewportKey: _viewportKey,
                                                    size: settings.toolbarSize,
                                                    searchController:
                                                        _searchController,
                                                    padding: padding,
                                                    direction:
                                                        Directionality.of(
                                                          context,
                                                        ),
                                                    inView: saveState.inView,
                                                    showTools:
                                                        settings.isInline &&
                                                        saveState.editable,
                                                    floatingExtent:
                                                        floatingEditor
                                                        ? floatingEditorHeaderExtent(
                                                            context,
                                                            settings
                                                                .toolbarSize
                                                                .size,
                                                          )
                                                        : null,
                                                  ),
                                            body: floatingEditor
                                                ? MenuTheme(
                                                    data:
                                                        kFloatingEditorMenuTheme,
                                                    child: PopupMenuTheme(
                                                      data:
                                                          PopupMenuTheme.of(
                                                            context,
                                                          ).copyWith(
                                                            shape:
                                                                kFloatingEditorMenuTheme
                                                                    .style!
                                                                    .shape!
                                                                    .resolve(
                                                                      {},
                                                                    ),
                                                          ),
                                                      child: body,
                                                    ),
                                                  )
                                                : body,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                          ),
                    ),
              ),
            ),
          );
        },
      ),
    );
  }

  FutureOr<bool> _confirmExit() {
    if (_runtime == null) return true;
    final request = _preventClose();
    if (request == null) return true;
    return _exitConfirmation ??= confirmClose(
      context,
      request,
      onSaveFailed: (error) {
        if (!mounted || _saveFailureVisible) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error?.toString() ?? request.message)),
        );
      },
    ).whenComplete(() => _exitConfirmation = null);
  }

  CloseRequest? _preventClose() {
    final saveState = _runtime?.editorController.saveCubit.state;
    final sessionDirty = _runtime?.editorSessionCubit?.isDirty ?? false;
    return saveState?.saved == .saved && !sessionDirty
        ? null
        : CloseRequest(
            message: AppLocalizations.of(context).thereAreUnsavedChanges,
            onSave: _saveBeforeClose,
          );
  }

  Future<bool> _saveBeforeClose() async {
    final runtime = _runtime;
    final bloc = runtime?.bloc;
    if (bloc == null || bloc.isClosed) return false;
    if (bloc.editorController.saveCubit.state.saved != .saved) {
      if (await bloc.save(force: true) == null) return false;
    } else {
      await runtime?.editorSessionCubit?.saveNow();
    }
    return bloc.editorController.saveCubit.state.saved == .saved &&
        !(runtime?.editorSessionCubit?.isDirty ?? false);
  }

  Map<Type, Action<Intent>> _buildActions(BuildContext context) {
    return <Type, Action<Intent>>{
      UndoIntent: UndoAction(context),
      RedoIntent: RedoAction(context),
      if (widget.embedding == null) NewIntent: NewAction(context),
      SvgExportIntent: SvgExportAction(context),
      ImageExportIntent: ImageExportAction(context),
      PdfExportIntent: PdfExportAction(context),
      ExportIntent: ExportAction(context),
      SettingsIntent: SettingsAction(context),
      ColorPaletteIntent: ColorPaletteAction(context),
      BackgroundIntent: BackgroundAction(context),
      ChangePathIntent: ChangePathAction(context),
      SaveIntent: SaveAction(context),
      ChangeToolIntent: ChangeToolAction(context),
      PacksIntent: PacksAction(context),
      ExitIntent: ExitAction(context),
      FullScreenIntent: FullScreenAction(context),
      HideUIIntent: HideUIAction(context),
      NextIntent: NextAction(context),
      PreviousIntent: PreviousAction(context),
      NextPageIntent: NextPageAction(context),
      PreviousPageIntent: PreviousPageAction(context),
      TogglePresentationIntent: TogglePresentationAction(context),
      PasteIntent: PasteAction(context),
      SelectAllIntent: SelectAllAction(context),
      ZoomIntent: ZoomAction(context),
      RotateIntent: RotateAction(context),
      RotateDragIntent: CallbackAction<RotateDragIntent>(onInvoke: (_) => null),
      ContextMenuIntent: ContextMenuAction(
        () => _viewportKey.currentState?.openContextMenu(),
      ),
      SearchIntent: CallbackAction<SearchIntent>(
        onInvoke: (_) {
          if (_searchController.isOpen) {
            _searchController.closeView(null);
            return null;
          }
          _searchController.openView();
          return null;
        },
      ),
    };
  }

  Map<ShortcutActivator, Intent> _buildShortcuts(EditorController controller) {
    var shortcuts = getEditorShortcuts();
    if (widget.embedding != null) {
      shortcuts = Map.from(shortcuts)
        ..removeWhere((key, intent) {
          return intent is ExportIntent ||
              intent is NewIntent ||
              intent is ImageExportIntent ||
              intent is PdfExportIntent ||
              intent is SvgExportIntent ||
              intent is SettingsIntent ||
              intent is ChangePathIntent ||
              intent is SaveIntent ||
              intent is PacksIntent ||
              intent is ZoomIntent ||
              intent is RotateIntent ||
              intent is ChangeToolIntent;
        });
    }
    return {
      for (final entry in shortcuts.entries)
        if (entry.value is! PasteIntent || !isBrowserPasteShortcut(entry.key))
          _EditorShortcutActivator(
            entry.key,
            isTextEditingShortcut(entry.value)
                ? () => controller.hasFocusedTextField
                : () => controller.isEditingText,
          ): entry.value,
    };
  }
}

/// Checks text input when a key arrives, without requiring a focus change or
/// a rebuild of the project's shortcuts.
class _EditorShortcutActivator extends ShortcutActivator {
  const _EditorShortcutActivator(this.activator, this.isBlocked);

  final ShortcutActivator activator;
  final bool Function() isBlocked;

  @override
  Iterable<LogicalKeyboardKey>? get triggers => activator.triggers;

  @override
  bool accepts(KeyEvent event, HardwareKeyboard state) =>
      activator.accepts(event, state) && !isBlocked();

  @override
  String debugDescribeKeys() => activator.debugDescribeKeys();
}

class _MainBody extends StatelessWidget {
  const _MainBody({required this.viewportKey});

  final GlobalKey<MainViewViewportState> viewportKey;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DocumentBloc, DocumentState>(
      buildWhen: (previous, current) =>
          (previous is DocumentLoadSuccess &&
              current is! DocumentLoadSuccess) ||
          (previous is! DocumentLoadSuccess && current is DocumentLoadSuccess),
      builder: (context, state) => BlocBuilder<ToolCubit, ToolRuntimeState>(
        buildWhen: (previous, current) =>
            previous.pinned != current.pinned ||
            previous.selection != current.selection,
        builder: (context, toolState) =>
            BlocBuilder<EditorInputCubit, EditorInputState>(
              buildWhen: (previous, current) =>
                  previous.hideUi != current.hideUi,
              builder: (context, inputState) =>
                  BlocBuilder<DocumentSaveCubit, DocumentSaveState>(
                    buildWhen: (previous, current) =>
                        previous.embedding != current.embedding ||
                        previous.fullScreen != current.fullScreen,
                    builder: (context, saveState) =>
                        BlocBuilder<WindowCubit, WindowState>(
                          builder: (context, windowState) =>
                              BlocBuilder<SettingsCubit, ButterflySettings>(
                                buildWhen: (previous, current) =>
                                    previous.toolbarPosition !=
                                        current.toolbarPosition ||
                                    previous.toolbarSize !=
                                        current.toolbarSize ||
                                    previous.toolbarRows !=
                                        current.toolbarRows ||
                                    previous.navigationRail !=
                                        current.navigationRail ||
                                    previous.navigatorPosition !=
                                        current.navigatorPosition ||
                                    previous.optionsPanelPosition !=
                                        current.optionsPanelPosition ||
                                    previous.zoomPosition !=
                                        current.zoomPosition ||
                                    previous.cameraControlsVisibility !=
                                        current.cameraControlsVisibility ||
                                    previous.zoomPanelControls !=
                                        current.zoomPanelControls ||
                                    previous.propertyPosition !=
                                        current.propertyPosition ||
                                    previous.hasFlag('floatingEditor') !=
                                        current.hasFlag('floatingEditor'),
                                builder: (context, settings) {
                                  return LayoutBuilder(
                                    builder: (context, constraints) =>
                                        _buildLayout(
                                          context,
                                          constraints,
                                          state,
                                          toolState,
                                          inputState,
                                          saveState,
                                          windowState,
                                          settings,
                                        ),
                                  );
                                },
                              ),
                        ),
                  ),
            ),
      ),
    );
  }

  Widget _buildLayout(
    BuildContext context,
    BoxConstraints constraints,
    DocumentState state,
    ToolRuntimeState toolState,
    EditorInputState inputState,
    DocumentSaveState saveState,
    WindowState windowState,
    ButterflySettings settings,
  ) {
    // Use PlatformDispatcher as a workaround for MediaQuery.viewInsets not updating fast enough. See: https://stackoverflow.com/a/64473806
    final Iterable<FlutterView> windowViews = PlatformDispatcher.instance.views;
    final double bottomInset = windowViews.isEmpty
        ? 0
        : windowViews.first.viewInsets.bottom /
              windowViews.first.devicePixelRatio;
    final bool isMobile = constraints.maxWidth < LeapBreakpoints.compact;
    final bool isLarge =
        constraints.maxWidth >= LeapBreakpoints.expanded &&
        (constraints.maxHeight + bottomInset) >= 400;

    final floatingEditor =
        settings.hasFlag('floatingEditor') &&
        MediaQuery.sizeOf(context).width >= LeapBreakpoints.expanded;
    final toolbar = EditToolbar(
      isMobile: isMobile,
      centered: true,
      direction: settings.toolbarPosition.axis,
      edgeAttached: floatingEditor,
    );
    final spacedToolbar = floatingEditor
        ? Padding(padding: const EdgeInsets.all(8), child: toolbar)
        : toolbar;
    final navigatorRailEnabled =
        settings.navigationRail || saveState.embedding != null;
    final fullScreen = windowState.fullScreen || saveState.fullScreen;
    final navigatorEnabled = context.select<EditorViewCubit, bool>(
      (cubit) => cubit.state.navigatorEnabled,
    );
    final showNavigator =
        isLarge &&
        ((navigatorRailEnabled && !fullScreen) ||
            (navigatorEnabled && (fullScreen || !navigatorRailEnabled))) &&
        state is DocumentLoadSuccess &&
        inputState.hideUi == .visible;
    final controls = _buildCenterControls(
      context,
      settings,
      fullScreen,
      inputState,
      isMobile,
      spacedToolbar,
      edgeAttached: floatingEditor,
    );
    final middle = Row(
      textDirection: .ltr,
      children: [
        if (showNavigator && settings.navigatorPosition == .left)
          NavigatorView(floating: floatingEditor),
        if (settings.toolbarPosition == .left &&
            !isMobile &&
            inputState.hideUi == .visible)
          spacedToolbar,
        Expanded(
          child: floatingEditor
              ? controls.overlays
              : Column(
                  children: [
                    ...controls.top,
                    Expanded(child: controls.overlays),
                    ...controls.bottom,
                  ],
                ),
        ),
        if (settings.toolbarPosition == .right && inputState.hideUi == .visible)
          spacedToolbar,
        if (showNavigator && settings.navigatorPosition == .right)
          NavigatorView(floating: floatingEditor),
      ],
    );

    return Stack(
      children: [
        MainViewViewport(
          key: viewportKey,
          cancelTouchesOnSystemBarReveal:
              !kIsWeb &&
              defaultTargetPlatform == TargetPlatform.android &&
              windowState.fullScreen,
        ),
        _buildSelectionListener(context, toolState),
        SafeArea(
          child: floatingEditor
              ? Column(
                  children: [
                    ...controls.top,
                    // The navigator only takes space between the toolbars.
                    Expanded(child: middle),
                    ...controls.bottom,
                  ],
                )
              : middle,
        ),
      ],
    );
  }

  Widget _buildSelectionListener(
    BuildContext context,
    ToolRuntimeState toolState,
  ) {
    return Listener(
      behavior: toolState.pinned || toolState.selection == null
          ? HitTestBehavior.translucent
          : .opaque,
      onPointerUp: (details) {
        if (toolState.pinned) return;
        context.read<ToolCubit>().resetSelection();
      },
    );
  }

  ({List<Widget> top, Widget overlays, List<Widget> bottom})
  _buildCenterControls(
    BuildContext context,
    ButterflySettings settings,
    bool fullScreen,
    EditorInputState inputState,
    bool isMobile,
    Widget toolbar, {
    required bool edgeAttached,
  }) {
    final pos = settings.toolbarPosition;
    final optPos = settings.optionsPanelPosition;
    final showToolbar =
        (((fullScreen || settings.toolbarRows > 1) && pos == .inline ||
                pos == .top) &&
            !isMobile) &&
        inputState.hideUi == .visible;
    final shareToolbarAndZoomEdge =
        !isMobile &&
        inputState.hideUi == .visible &&
        _toolbarAndZoomShareVerticalEdge(settings);
    final combineTopToolbarAndZoom = showToolbar && shareToolbarAndZoomEdge;
    final combineBottomToolbarAndZoom =
        pos == .bottom && shareToolbarAndZoomEdge;

    return (
      top: [
        if (showToolbar)
          combineTopToolbarAndZoom
              ? _buildCombinedToolbarAndZoom(
                  settings,
                  toolbar,
                  edgeAttached: edgeAttached,
                )
              : toolbar,
        if (optPos == .top && inputState.hideUi == .visible)
          ToolbarView(edgeAttached: edgeAttached),
      ],
      overlays: Stack(
        children: [
          _buildZoomAndTools(
            context,
            settings,
            isMobile,
            inputState,
            hideZoomTools:
                combineTopToolbarAndZoom || combineBottomToolbarAndZoom,
          ),
          Align(
            alignment: switch (settings.propertyPosition) {
              .topRight => Alignment.topRight,
              .topLeft => Alignment.topLeft,
              .bottomRight => Alignment.bottomRight,
              .bottomLeft => Alignment.bottomLeft,
            },
            child: PropertyView(
              position: settings.propertyPosition,
              edgeAttached: edgeAttached,
            ),
          ),
        ],
      ),
      bottom: [
        if (optPos == .bottom && inputState.hideUi == .visible)
          ToolbarView(edgeAttached: edgeAttached),
        if ((isMobile || pos == .bottom) && inputState.hideUi == .visible)
          combineBottomToolbarAndZoom
              ? _buildCombinedToolbarAndZoom(
                  settings,
                  toolbar,
                  edgeAttached: edgeAttached,
                )
              : toolbar,
      ],
    );
  }

  bool _toolbarAndZoomShareVerticalEdge(ButterflySettings settings) =>
      switch (settings.toolbarPosition) {
        .top =>
          settings.zoomPosition == .topLeft ||
              settings.zoomPosition == .topRight,
        .bottom =>
          settings.zoomPosition == .bottomLeft ||
              settings.zoomPosition == .bottomRight,
        _ => false,
      };

  Widget _buildCombinedToolbarAndZoom(
    ButterflySettings settings,
    Widget toolbar, {
    bool edgeAttached = false,
  }) {
    final isLeft =
        settings.zoomPosition == .topLeft ||
        settings.zoomPosition == .bottomLeft;
    final zoomTools = SizedBox(
      width: settings.zoomPanelControls.panelWidth(),
      child: _buildZoomToolsRow(settings, false, edgeAttached: edgeAttached),
    );
    final children = <Widget>[
      zoomTools,
      Expanded(child: Align(child: toolbar)),
    ];
    return Padding(
      padding: edgeAttached
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        spacing: 8,
        children: isLeft ? children : children.reversed.toList(),
      ),
    );
  }

  Widget _buildZoomAndTools(
    BuildContext context,
    ButterflySettings settings,
    bool isMobile,
    EditorInputState inputState, {
    bool hideZoomTools = false,
  }) {
    final edgeAttached =
        settings.hasFlag('floatingEditor') &&
        MediaQuery.sizeOf(context).width >= LeapBreakpoints.expanded;
    return Padding(
      padding: edgeAttached ? EdgeInsets.zero : const EdgeInsets.all(8.0),
      child: Align(
        alignment: switch (settings.zoomPosition) {
          .topRight => Alignment.topRight,
          .topLeft => Alignment.topLeft,
          .bottomRight => Alignment.bottomRight,
          .bottomLeft => Alignment.bottomLeft,
        },
        child: SizedBox(
          width: settings.zoomPanelControls.panelWidth(),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: switch (settings.zoomPosition) {
              .topRight || .bottomRight => CrossAxisAlignment.end,
              .topLeft || .bottomLeft => CrossAxisAlignment.start,
            },
            children: [
              if (!hideZoomTools)
                _buildZoomToolsRow(
                  settings,
                  isMobile,
                  edgeAttached: edgeAttached,
                ),
              if (inputState.hideUi == .touch)
                FloatingActionButton.small(
                  tooltip: AppLocalizations.of(context).exit,
                  child: const Icon(PhosphorIconsLight.door),
                  onPressed: () {
                    context.read<EditorInputCubit>().exitHideUI();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildZoomToolsRow(
    ButterflySettings settings,
    bool isMobile, {
    bool edgeAttached = false,
  }) {
    final isLeft =
        settings.zoomPosition == .topLeft ||
        settings.zoomPosition == .bottomLeft;
    final children = [
      const PenOnlyToggle(),
      if (settings.cameraControlsVisibility != CameraControlsVisibility.hidden)
        Flexible(
          child: ZoomView(isMobile: isMobile, edgeAttached: edgeAttached),
        ),
    ];
    return Row(
      mainAxisAlignment: isLeft ? MainAxisAlignment.start : .end,
      spacing: 8,
      children: isLeft ? children.reversed.toList() : children,
    );
  }
}
