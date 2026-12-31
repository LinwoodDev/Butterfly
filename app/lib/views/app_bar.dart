import 'dart:math';

import 'package:butterfly/actions/full_screen.dart';
import 'package:butterfly/actions/shortcuts.dart' show keybinder;
import 'package:butterfly/actions/background.dart';
import 'package:butterfly/actions/change_path.dart';
import 'package:butterfly/actions/settings.dart';
import 'package:butterfly/actions/svg_export.dart';
import 'package:butterfly/api/open.dart';
import 'package:butterfly/api/save.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/dialogs/collaboration/dialog.dart';
import 'package:butterfly/main.dart';
import 'package:butterfly/services/import.dart';
import 'package:butterfly/services/network.dart';
import 'package:butterfly/views/edit.dart';
import 'package:butterfly/visualizer/asset.dart';
import 'package:butterfly/widgets/search.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_leap/material_leap.dart';
import 'package:networker/networker.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:synchronized/synchronized.dart';

import '../actions/export.dart';
import '../actions/image_export.dart';
import '../actions/new.dart';
import '../actions/packs.dart';
import '../actions/pdf_export.dart';
import '../actions/save.dart';
import '../bloc/document_bloc.dart';
import '../cubits/settings.dart';
import '../embed/action.dart';
import '../embed/embedding.dart';
import 'floating_style.dart';
import 'navigator/view.dart';

import 'package:lw_file_system/lw_file_system.dart';

const _floatingNameBorder = UnderlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(10)),
);
const kFloatingEditorMenuTheme = MenuThemeData(
  style: MenuStyle(
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
  ),
);

class PadAppBar extends StatelessWidget implements PreferredSizeWidget {
  final GlobalKey viewportKey;
  final ToolbarSize size;
  final bool showTools;
  final SearchController searchController;
  final EdgeInsets? padding;
  final bool inView;
  final TextDirection direction;
  final double? floatingExtent;

  PadAppBar({
    super.key,
    required this.viewportKey,
    required this.size,
    required this.searchController,
    required this.direction,
    this.showTools = true,
    this.inView = false,
    this.padding,
    this.floatingExtent,
  });

  late final windowTitleBar = _buildWindowTitleBar();
  bool get floating => floatingExtent != null;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Directionality(
        textDirection: .ltr,
        child: floating
            ? MenuTheme(
                data: kFloatingEditorMenuTheme,
                child: _buildFloatingBar(context),
              )
            : windowTitleBar,
      ),
    );
  }

  Widget _buildFloatingBar(BuildContext context) {
    final nativeTitleBar = context.select<SettingsCubit, bool>(
      (cubit) => cubit.state.nativeTitleBar,
    );
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: preferredSize.height,
        child: Stack(
          // Card shadows must continue onto the canvas below the header.
          clipBehavior: Clip.none,
          children: [
            const Positioned.fill(
              child: WindowFreeSpace<SettingsCubit, ButterflySettings>(),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: kFloatingEditorInset),
                  child: _buildLeading(),
                ),
                const SizedBox(width: kFloatingEditorInset),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: kFloatingEditorInset),
                    child: MediaQuery.withClampedTextScaling(
                      // Keep the standard app-bar title scaling limit.
                      maxScaleFactor: kFloatingEditorMaxTitleScale,
                      child: _buildTitle(),
                    ),
                  ),
                ),
                const SizedBox(width: kFloatingEditorInset),
                if (isWindow && !inView && !nativeTitleBar)
                  Align(
                    alignment: Alignment.topRight,
                    child: Material(
                      color: ColorScheme.of(context).surfaceContainer,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: kFloatingEditorRadius,
                        ),
                        side: BorderSide(
                          color: ColorScheme.of(context).outlineVariant,
                        ),
                      ),
                      child:
                          const WindowButtons<SettingsCubit, ButterflySettings>(
                            height: 40,
                          ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  WindowTitleBar _buildWindowTitleBar() =>
      WindowTitleBar<SettingsCubit, ButterflySettings>(
        leadingWidth: 60,
        height: max(70, showTools ? size.size + 20 : 0),
        titleIgnorePointer: false,
        inView: inView,
        leading: _buildLeading(),
        title: _buildTitle(),
      );

  Widget _buildLeading() => Directionality(
    textDirection: direction,
    child: Padding(
      padding: EdgeInsets.only(left: floating ? kFloatingEditorInset : 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isLarge =
              MediaQuery.sizeOf(context).width < LeapBreakpoints.expanded;
          final menu = MainPopupMenu(
            viewportKey: viewportKey,
            isLarge: isLarge,
            padding: padding,
            floating: floating,
          );
          return floating
              ? SizedBox.square(
                  dimension: floatingExtent,
                  child: Card(
                    margin: EdgeInsets.zero,
                    shape: kFloatingEditorShape,
                    elevation: 6,
                    child: Center(child: menu),
                  ),
                )
              : menu;
        },
      ),
    ),
  );

  Widget _buildTitle() => Directionality(
    textDirection: direction,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final isMobile =
            MediaQuery.sizeOf(context).width < LeapBreakpoints.compact;
        return _AppBarTitle(
          isMobile: isMobile,
          searchController: searchController,
          floatingExtent: floatingExtent,
          showTools: showTools,
        );
      },
    ),
  );

  @override
  Size get preferredSize => floating
      ? Size.fromHeight(floatingExtent! + kFloatingEditorInset)
      : windowTitleBar.preferredSize;
}

class _AppBarTitle extends StatefulWidget {
  final SearchController searchController;
  final double? floatingExtent;
  final bool showTools;
  bool get floating => floatingExtent != null;

  const _AppBarTitle({
    required this.isMobile,
    required this.searchController,
    this.floatingExtent,
    this.showTools = true,
  });

  final bool isMobile;

  @override
  State<_AppBarTitle> createState() => _AppBarTitleState();
}

class _AppBarTitleState extends State<_AppBarTitle> {
  final _nameSubmitLock = Lock();
  final TextEditingController _nameController = .new(),
      _areaController = TextEditingController();
  final FocusNode _nameFocusNode = .new(), _areaFocusNode = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _nameFocusNode.dispose();
    _areaFocusNode.dispose();
    super.dispose();
  }

  String _titleFilePath(
    DocumentState state,
    EditorController controller,
    String name,
  ) {
    if (state is! DocumentLoaded) return name;
    final location = controller.saveCubit.state.location;
    return state.fileSystem
        .buildDocumentSystem(
          controller.settingsCubit.getRemote(location.remote),
        )
        .convertNameToFileSystem(
          name: name,
          suffix: location.fileType == .textNote ? '.tbfly' : '.bfly',
          directory: location.parent,
        );
  }

  Future<void> _submitTitle(
    DocumentBloc bloc,
    String? value, {
    Area? area,
    String? areaName,
  }) => _nameSubmitLock.synchronized(() async {
    final submitted =
        value ?? (area == null ? _nameController.text : _areaController.text);
    final currentState = bloc.state;
    if (currentState is! DocumentLoadSuccess) return;
    if (area != null && areaName != null) {
      if (!mounted || currentState.currentAreaName != areaName) return;
      final name = submitted.trim();
      if (name == areaName) return;
      final error = defaultNameValidator(
        context,
        currentState.page.getAreaNames().toList(),
      )(areaName)(name);
      if (error != null) {
        _areaController.text = areaName;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
        return;
      }
      bloc.add(
        AreaChanged(
          areaName,
          (currentState.currentArea ?? area).copyWith(name: name),
          false,
          currentState.pageName,
        ),
      );
      return;
    }
    if (submitted == currentState.metadata.name) return;
    final controller = bloc.editorController;
    final saveState = controller.saveCubit.state;
    if (saveState.embedding != null) {
      bloc.add(DocumentDescriptionChanged(name: submitted));
      return;
    }
    final location = saveState.location;
    if (saveState.isCreating && (location.fileType?.isNote() ?? false)) {
      final savedLocation = await controller.saveCubit.save(
        bloc,
        controller.networkingService,
        location: location.copyWith(
          path: _titleFilePath(currentState, controller, submitted),
        ),
        name: submitted,
        force: true,
        editorSessionCubit: controller.editorSessionCubit,
      );
      if (!location.isEmpty &&
          !savedLocation.isEmpty &&
          (location.path != savedLocation.path ||
              location.remote != savedLocation.remote)) {
        final documentSystem = currentState.fileSystem.buildDocumentSystem(
          controller.settingsCubit.getRemote(location.remote),
        );
        await documentSystem.deleteAsset(location.path);
        await controller.settingsCubit.moveAssetReferences(
          location,
          savedLocation,
        );
      }
    }
    bloc.add(DocumentDescriptionChanged(name: submitted));
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DocumentBloc>();
    return BlocBuilder<DocumentSaveCubit, DocumentSaveState>(
      buildWhen: (previous, current) =>
          previous.location != current.location ||
          previous.absolute != current.absolute ||
          previous.saved != current.saved ||
          previous.isCreating != current.isCreating ||
          previous.isSaveDelayed != current.isSaveDelayed ||
          previous.embedding?.save != current.embedding?.save ||
          previous.embedding?.editable != current.embedding?.editable ||
          previous.embedding?.fileName != current.embedding?.fileName,
      builder: (context, currentIndex) =>
          BlocBuilder<DocumentBloc, DocumentState>(
            buildWhen: (previous, current) {
              if (previous is! DocumentLoadSuccess &&
                  current is DocumentLoadSuccess) {
                return true;
              }
              if (previous is! DocumentLoadSuccess ||
                  current is! DocumentLoadSuccess) {
                return true;
              }
              return previous.currentAreaName != current.currentAreaName ||
                  previous.metadata != current.metadata;
            },
            builder: (context, state) {
              final area = state is DocumentLoadSuccess
                  ? state.currentArea
                  : null;
              final areaName = state is DocumentLoadSuccess
                  ? state.currentAreaName
                  : null;
              final displayedName = state is DocumentLoaded
                  ? state.metadata.name
                  : '';
              if (!_nameFocusNode.hasFocus &&
                  displayedName != _nameController.text) {
                _nameController.text = displayedName;
              }
              if (!_areaFocusNode.hasFocus &&
                  _areaController.text != (area?.name ?? '')) {
                _areaController.text = area?.name ?? '';
              }
              return BlocBuilder<SettingsCubit, ButterflySettings>(
                buildWhen: (previous, current) =>
                    previous.flags != current.flags ||
                    previous.showSaveButton != current.showSaveButton,
                builder: (context, settings) => LayoutBuilder(
                  builder: (context, constraints) => Row(
                    textDirection: .ltr,
                    mainAxisAlignment: .center,
                    crossAxisAlignment: widget.floating
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: (constraints.maxWidth - 16).clamp(
                            100.0,
                            300.0,
                          ),
                        ),
                        child: widget.floating
                            ? SearchButton(
                                controller: widget.searchController,
                                viewShape: kFloatingEditorShape,
                                isFullScreen: false,
                                anchorBuilder: (context, searchButton) => Card(
                                  margin: EdgeInsets.zero,
                                  shape: kFloatingEditorShape,
                                  elevation: 6,
                                  child: SizedBox(
                                    height: widget.floatingExtent,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical:
                                            kFloatingEditorTitleVerticalInset,
                                      ),
                                      child: _buildAppBar(
                                        state,
                                        area,
                                        areaName,
                                        bloc,
                                        currentIndex,
                                        context,
                                        settings,
                                        searchButton: searchButton,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : _buildAppBar(
                                state,
                                area,
                                areaName,
                                bloc,
                                currentIndex,
                                context,
                                settings,
                              ),
                      ),
                      SizedBox(
                        width: widget.floating ? kFloatingEditorInset : 8,
                      ),
                      if (!widget.isMobile)
                        Flexible(
                          child: BlocBuilder<SettingsCubit, ButterflySettings>(
                            buildWhen: (previous, current) =>
                                previous.toolbarPosition !=
                                    current.toolbarPosition ||
                                previous.toolbarRows != current.toolbarRows,
                            builder: (context, settings) => Stack(
                              children: [
                                const WindowFreeSpace<
                                  SettingsCubit,
                                  ButterflySettings
                                >(),
                                settings.isInline &&
                                        (!widget.floating || widget.showTools)
                                    ? Align(
                                        alignment: widget.floating
                                            ? Alignment.topRight
                                            : Alignment.centerRight,
                                        child: EditToolbar(
                                          isMobile: false,
                                          edgeAttached: widget.floating,
                                          floatingRowExtent:
                                              widget.floatingExtent,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
    );
  }

  Widget _buildAppBar(
    DocumentState state,
    Area? area,
    String? areaName,
    DocumentBloc bloc,
    DocumentSaveState currentIndex,
    BuildContext context,
    ButterflySettings settings, {
    Widget? searchButton,
  }) {
    final cubit = context.read<EditorController>();
    return Row(
      textDirection: .ltr,
      children: [
        Flexible(
          child: StreamBuilder<NetworkState?>(
            stream: context.read<EditorController>().networkingService.stream,
            builder: (context, snapshot) {
              return StatefulBuilder(
                builder: (context, setState) {
                  Future<void> submit(String? value) =>
                      _submitTitle(bloc, value, area: area, areaName: areaName);
                  final readOnly = currentIndex.embedding?.editable == false;
                  Widget titleDetail(Widget child) => Padding(
                    padding: widget.floating
                        ? const EdgeInsets.symmetric(horizontal: 12)
                        : EdgeInsets.zero,
                    child: child,
                  );

                  Widget title = Column(
                    mainAxisAlignment: .start,
                    crossAxisAlignment: .stretch,
                    mainAxisSize: .min,
                    children: [
                      Focus(
                        onFocusChange: (hasFocus) {
                          if (!hasFocus) submit(null);
                        },
                        child: TextFormField(
                          controller: area == null
                              ? _nameController
                              : _areaController,
                          focusNode: area == null
                              ? _nameFocusNode
                              : _areaFocusNode,
                          onFieldSubmitted: submit,
                          onSaved: submit,
                          readOnly: readOnly,
                          decoration: InputDecoration(
                            filled: !widget.floating || !readOnly,
                            border: widget.floating
                                ? _floatingNameBorder
                                : null,
                            enabledBorder: widget.floating
                                ? _floatingNameBorder.copyWith(
                                    borderSide: BorderSide.none,
                                  )
                                : null,
                            hintText: AppLocalizations.of(context).untitled,
                          ),
                        ),
                      ),
                      if (snapshot.data?.connection is NetworkerClient) ...[
                        titleDetail(
                          Text(
                            AppLocalizations.of(context).collaboration,
                            style: TextTheme.of(context).bodySmall,
                            maxLines: widget.floating ? 1 : null,
                            overflow: widget.floating
                                ? TextOverflow.ellipsis
                                : null,
                          ),
                        ),
                      ] else
                        ListenableBuilder(
                          listenable: Listenable.merge([
                            _nameController,
                            _nameFocusNode,
                          ]),
                          builder: (context, child) {
                            final currentNameFilePath = _titleFilePath(
                              state,
                              cubit,
                              _nameController.text,
                            );
                            var showCurrentNameFilePath =
                                currentIndex.isCreating &&
                                area == null &&
                                _nameFocusNode.hasFocus &&
                                currentNameFilePath !=
                                    currentIndex.location.path;
                            if (currentIndex.location.isEmpty &&
                                area == null &&
                                !showCurrentNameFilePath) {
                              return SizedBox();
                            }
                            return Tooltip(
                              message: currentIndex.location.identifier,
                              child: titleDetail(
                                Text(
                                  showCurrentNameFilePath
                                      ? currentNameFilePath
                                      : ((currentIndex.absolute &&
                                                    currentIndex
                                                        .location
                                                        .path
                                                        .isEmpty)
                                                ? currentIndex.location.fileType
                                                      ?.getLocalizedName(
                                                        context,
                                                      )
                                                : currentIndex
                                                      .location
                                                      .pathWithoutLeadingSlash) ??
                                            AppLocalizations.of(context)
                                                .document,
                                  style: TextTheme.of(context).bodySmall
                                      ?.copyWith(
                                        fontStyle: showCurrentNameFilePath
                                            ? FontStyle.italic
                                            : FontStyle.normal,
                                      ),
                                  maxLines: widget.floating ? 1 : null,
                                  overflow: widget.floating
                                      ? TextOverflow.ellipsis
                                      : null,
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  );
                  return title;
                },
              );
            },
          ),
        ),
        SizedBox(width: widget.floating ? kFloatingEditorInset : 8),
        if (state is DocumentLoadSuccess) ...[
          if ((!cubit.saveCubit.hasAutosave(cubit.networkingService) ||
                  settings.showSaveButton) &&
              currentIndex.embedding?.save != false)
            SizedBox(
              width: 42,
              child: Builder(
                builder: (context) {
                  Widget icon = PhosphorIcon(switch (currentIndex.saved) {
                    .saving => PhosphorIconsLight.download,
                    _ when currentIndex.isSaveDelayed =>
                      PhosphorIconsLight.clock,
                    .saved => PhosphorIconsFill.floppyDisk,
                    .unsaved || .absoluteRead => PhosphorIconsLight.floppyDisk,
                  });
                  String tooltip = switch (currentIndex.saved) {
                    .saving => AppLocalizations.of(context).saving,
                    _ when currentIndex.isSaveDelayed => AppLocalizations.of(
                      context,
                    ).saveDelayed,
                    .saved => AppLocalizations.of(context).saved,
                    .unsaved => AppLocalizations.of(context).unsaved,
                    .absoluteRead => AppLocalizations.of(context).readOnly,
                  };
                  final canSave =
                      currentIndex.saved == .unsaved ||
                      currentIndex.isSaveDelayed;
                  return IconButton(
                    icon: icon,
                    tooltip: tooltip,
                    onPressed: canSave
                        ? () {
                            Actions.maybeInvoke<SaveIntent>(
                              context,
                              SaveIntent(),
                            );
                          }
                        : null,
                  );
                },
              ),
            ),
          if (state.currentAreaName.isNotEmpty)
            IconButton(
              icon: const PhosphorIcon(PhosphorIconsLight.signOut),
              tooltip: AppLocalizations.of(context).exitArea,
              onPressed: () {
                context.read<DocumentBloc>().add(
                  CurrentAreaChanged('', pageName: state.pageName),
                );
              },
            ),
          if (state.absolute)
            IconButton(
              icon: PhosphorIcon(currentIndex.location.fileType.icon()),
              tooltip: AppLocalizations.of(context).export,
              onPressed: () => context.read<ImportService>().export(),
            ),
          searchButton ?? SearchButton(controller: widget.searchController),
        ],
      ],
    );
  }
}

class MainPopupMenu extends StatelessWidget {
  final GlobalKey viewportKey;
  final bool isLarge;
  final EdgeInsets? padding;
  final bool floating;

  const MainPopupMenu({
    super.key,
    required this.viewportKey,
    required this.isLarge,
    this.padding,
    this.floating = false,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EditorController>();
    final windowCubit = context.read<WindowCubit>();
    final loaded = context.select<DocumentBloc, bool>(
      (bloc) => bloc.state is DocumentLoadSuccess,
    );
    return BlocSelector<
      SettingsCubit,
      ButterflySettings,
      ({bool collaboration, List<AssetLocation> history, bool navigationRail})
    >(
      selector: (state) => (
        collaboration: state.hasFlag('collaboration'),
        history: state.history,
        navigationRail: state.navigationRail,
      ),
      builder: (context, settings) {
        return BlocSelector<WindowCubit, WindowState, bool>(
          selector: (state) => state.fullScreen,
          builder: (context, fullScreen) {
            return BlocSelector<
              DocumentSaveCubit,
              DocumentSaveState,
              ({
                Embedding? embedding,
                bool fullScreen,
                bool hasPath,
                SaveState saved,
              })
            >(
              selector: (state) => (
                embedding: state.embedding,
                fullScreen: state.fullScreen,
                hasPath: state.location.path.isNotEmpty,
                saved: state.saved,
              ),
              builder: (context, saveState) {
                return BlocSelector<
                  EditorInputCubit,
                  EditorInputState,
                  HideState
                >(
                  selector: (state) => state.hideUi,
                  builder: (context, hideUi) {
                    final size = MediaQuery.sizeOf(context);
                    final navigatorRailEnabled =
                        settings.navigationRail || saveState.embedding != null;
                    final effectiveFullScreen =
                        fullScreen || saveState.fullScreen;
                    final openNavigatorAsSidebar =
                        effectiveFullScreen ||
                        (!navigatorRailEnabled &&
                            size.width >= LeapBreakpoints.expanded);
                    final showNavigatorDialog =
                        MediaQuery.sizeOf(context).width <
                            LeapBreakpoints.expanded ||
                        !navigatorRailEnabled ||
                        effectiveFullScreen ||
                        hideUi != .visible;
                    return MenuAnchor(
                      alignmentOffset: floating
                          ? const Offset(0, kFloatingEditorInset)
                          : Offset.zero,
                      menuChildren: [
                        ...[
                          if (saveState.embedding == null)
                            MenuItemButton(
                              leadingIcon: const PhosphorIcon(
                                PhosphorIconsLight.house,
                              ),
                              child: Text(AppLocalizations.of(context).home),
                              onPressed: () async {
                                final router = GoRouter.of(context);
                                final bloc = context.read<DocumentBloc>();
                                await bloc.save();
                                if (router.canPop()) {
                                  router.pop();
                                } else {
                                  router.go('/');
                                }
                              },
                            ),
                          if (loaded &&
                              saveState.hasPath &&
                              saveState.embedding == null)
                            MenuItemButton(
                              leadingIcon: const PhosphorIcon(
                                PhosphorIconsLight.folder,
                                textDirection: .ltr,
                              ),
                              onPressed: () =>
                                  Actions.maybeInvoke<ChangePathIntent>(
                                    context,
                                    const ChangePathIntent(),
                                  ),
                              child: Text(
                                AppLocalizations.of(context).changeDocumentPath,
                              ),
                            ),
                          MenuItemButton(
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsLight.image,
                            ),
                            shortcut: keybinder.getActivator(
                              backgroundShortcut.id,
                            ) as SingleActivator,
                            onPressed: () {
                              Actions.maybeInvoke<BackgroundIntent>(
                                context,
                                BackgroundIntent(),
                              );
                            },
                            child: Text(
                              AppLocalizations.of(context).background,
                            ),
                          ),
                          SubmenuButton(
                            menuChildren: [
                              MenuItemButton(
                                leadingIcon: const PhosphorIcon(
                                  PhosphorIconsLight.archive,
                                ),
                                shortcut: keybinder.getActivator(
                                  exportShortcut.id,
                                ) as SingleActivator,
                                onPressed: () async {
                                  Actions.maybeInvoke<ExportIntent>(
                                    context,
                                    ExportIntent(),
                                  );
                                },
                                child: Text(
                                  AppLocalizations.of(context).packagedFile,
                                ),
                              ),
                              MenuItemButton(
                                leadingIcon: const PhosphorIcon(
                                  PhosphorIconsLight.file,
                                  textDirection: .ltr,
                                ),
                                shortcut: const SingleActivator(
                                  LogicalKeyboardKey.keyE,
                                  control: true,
                                  shift: true,
                                ),
                                onPressed: () async {
                                  Actions.maybeInvoke<ExportIntent>(
                                    context,
                                    ExportIntent(isText: true),
                                  );
                                },
                                child: Text(
                                  AppLocalizations.of(context).rawFile,
                                ),
                              ),
                              MenuItemButton(
                                leadingIcon: const PhosphorIcon(
                                  PhosphorIconsLight.fileSvg,
                                  textDirection: .ltr,
                                ),
                                shortcut: const SingleActivator(
                                  LogicalKeyboardKey.keyE,
                                  alt: true,
                                  control: true,
                                ),
                                onPressed: () async {
                                  Actions.maybeInvoke<SvgExportIntent>(
                                    context,
                                    SvgExportIntent(),
                                  );
                                },
                                child: Text(AppLocalizations.of(context).svg),
                              ),
                              MenuItemButton(
                                leadingIcon: const PhosphorIcon(
                                  PhosphorIconsLight.fileImage,
                                  textDirection: .ltr,
                                ),
                                shortcut: const SingleActivator(
                                  LogicalKeyboardKey.keyE,
                                  alt: true,
                                  control: true,
                                  shift: true,
                                ),
                                onPressed: () {
                                  Actions.maybeInvoke<ImageExportIntent>(
                                    context,
                                    ImageExportIntent(),
                                  );
                                },
                                child: Text(AppLocalizations.of(context).image),
                              ),
                              MenuItemButton(
                                leadingIcon: const PhosphorIcon(
                                  PhosphorIconsLight.filePdf,
                                  textDirection: .ltr,
                                ),
                                shortcut: const SingleActivator(
                                  LogicalKeyboardKey.keyP,
                                  shift: true,
                                  control: true,
                                ),
                                onPressed: () {
                                  Actions.maybeInvoke<PdfExportIntent>(
                                    context,
                                    PdfExportIntent(),
                                  );
                                },
                                child: Text(AppLocalizations.of(context).pdf),
                              ),
                              MenuItemButton(
                                leadingIcon: const PhosphorIcon(
                                  PhosphorIconsLight.notebook,
                                ),
                                onPressed: () async {
                                  final bloc = context.read<DocumentBloc>();
                                  final state = bloc.state;
                                  if (state is! DocumentLoadSuccess) return;
                                  final data = await state.saveData();
                                  if (!context.mounted) return;
                                  exportXopp(
                                    context,
                                    xoppExporter(data),
                                    fileName: state.metadata.name,
                                  );
                                },
                                child: const Text('Xournal++'),
                              ),
                            ],
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsLight.paperPlaneRight,
                            ),
                            child: Text(AppLocalizations.of(context).export),
                          ),
                          MenuItemButton(
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsLight.package,
                            ),
                            shortcut: const SingleActivator(
                              LogicalKeyboardKey.keyP,
                              control: true,
                              alt: true,
                            ),
                            onPressed: () {
                              Actions.maybeInvoke<PacksIntent>(
                                context,
                                PacksIntent(),
                              );
                            },
                            child: Text(AppLocalizations.of(context).packs),
                          ),
                          const Divider(),
                        ],
                        if (showNavigatorDialog) ...[
                          ...NavigatorPage.values
                              .where(
                                (page) =>
                                    saveState.embedding == null ||
                                    page != .files,
                              )
                              .map(
                                (e) => MenuItemButton(
                                  leadingIcon: PhosphorIcon(e.icon()),
                                  child: Text(e.getLocalizedName(context)),
                                  onPressed: () {
                                    final viewCubit = context
                                        .read<EditorViewCubit>();
                                    viewCubit.setNavigator(
                                      page: e,
                                      enabled: openNavigatorAsSidebar
                                          ? true
                                          : null,
                                    );
                                    if (openNavigatorAsSidebar) return;
                                    final bloc = context.read<DocumentBloc>();
                                    final transformCubit = context
                                        .read<TransformCubit>();
                                    showDialog(
                                      context: context,
                                      builder: (context) => MultiBlocProvider(
                                        providers: [
                                          BlocProvider.value(value: bloc),
                                          BlocProvider.value(
                                            value: transformCubit,
                                          ),
                                          if (cubit.editorSessionCubit != null)
                                            BlocProvider.value(
                                              value: cubit.editorSessionCubit!,
                                            ),
                                          BlocProvider.value(
                                            value: cubit.rendererCubit,
                                          ),
                                          BlocProvider.value(
                                            value: cubit.toolCubit,
                                          ),
                                          BlocProvider.value(
                                            value: cubit.inputCubit,
                                          ),
                                          BlocProvider.value(
                                            value: cubit.saveCubit,
                                          ),
                                          BlocProvider.value(
                                            value: cubit.viewCubit,
                                          ),
                                        ],
                                        child: RepositoryProvider.value(
                                          value: cubit,
                                          child: DocumentNavigator(
                                            asDialog: true,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                          const Divider(),
                        ],
                        if (saveState.embedding == null) ...[
                          MenuItemButton(
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsLight.filePlus,
                              textDirection: .ltr,
                            ),
                            shortcut: const SingleActivator(
                              LogicalKeyboardKey.keyN,
                              control: true,
                            ),
                            onPressed: () {
                              Actions.maybeInvoke<NewIntent>(
                                context,
                                NewIntent(),
                              );
                            },
                            child: Text(
                              AppLocalizations.of(context).newContent,
                            ),
                          ),
                          MenuItemButton(
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsLight.file,
                              textDirection: .ltr,
                            ),
                            shortcut: const SingleActivator(
                              LogicalKeyboardKey.keyN,
                              shift: true,
                              control: true,
                            ),
                            onPressed: () {
                              Actions.maybeInvoke<NewIntent>(
                                context,
                                NewIntent(fromTemplate: true),
                              );
                            },
                            child: Text(AppLocalizations.of(context).templates),
                          ),
                        ],
                        if (saveState.embedding == null) ...[
                          SubmenuButton(
                            menuChildren: settings.history
                                .map(
                                  (e) => MenuItemButton(
                                    child: Text(e.identifier),
                                    onPressed: () => openFile(context, true, e),
                                  ),
                                )
                                .toList(),
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsLight.clock,
                            ),
                            child: Text(
                              AppLocalizations.of(context).recentFiles,
                            ),
                          ),
                          MenuItemButton(
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsLight.gear,
                            ),
                            shortcut: const SingleActivator(
                              LogicalKeyboardKey.keyS,
                              alt: true,
                              control: true,
                            ),
                            onPressed: () => openSettings(context),
                            child: Text(AppLocalizations.of(context).settings),
                          ),
                          MenuItemButton(
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsLight.eyeSlash,
                            ),
                            shortcut: const SingleActivator(
                              LogicalKeyboardKey.f12,
                            ),
                            onPressed: () {
                              context
                                  .read<EditorInputCubit>()
                                  .enterTouchHideUI();
                            },
                            child: Text(AppLocalizations.of(context).hideUI),
                          ),
                        ],
                        if (saveState.embedding?.fullScreen.canToggle != false)
                          BlocBuilder<WindowCubit, WindowState>(
                            buildWhen: (previous, current) =>
                                previous.fullScreen != current.fullScreen,
                            builder: (context, windowState) {
                              final isFullScreen = saveState.embedding != null
                                  ? saveState.fullScreen
                                  : windowState.fullScreen;
                              return MenuItemButton(
                                leadingIcon: isFullScreen
                                    ? const PhosphorIcon(
                                        PhosphorIconsLight.arrowsIn,
                                      )
                                    : const PhosphorIcon(
                                        PhosphorIconsLight.arrowsOut,
                                      ),
                                shortcut: const SingleActivator(
                                  LogicalKeyboardKey.f11,
                                ),
                                onPressed: () async {
                                  await toggleFullScreen(cubit, windowCubit);
                                },
                                child: Text(
                                  LeapLocalizations.of(context).fullScreen,
                                ),
                              );
                            },
                          ),
                        if (saveState.embedding == null &&
                            settings.collaboration)
                          BlocBuilder<NetworkingService, NetworkState?>(
                            bloc: context
                                .read<EditorController>()
                                .networkingService,
                            builder: (_, state) {
                              final isOpen = state?.connection.isOpen ?? false;
                              return MenuItemButton(
                                leadingIcon: isOpen
                                    ? Icon(
                                        PhosphorIconsFill.users,
                                        color: ColorScheme.of(context).primary,
                                      )
                                    : Icon(PhosphorIconsLight.users),
                                onPressed: () =>
                                    showCollaborationDialog(context),
                                child: Text(
                                  AppLocalizations.of(context).collaboration,
                                  style: TextStyle(
                                    color: isOpen
                                        ? ColorScheme.of(context).primary
                                        : null,
                                  ),
                                ),
                              );
                            },
                          ),
                        if (saveState.embedding?.onOpen != null) ...[
                          MenuItemButton(
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsLight.folder,
                            ),
                            onPressed: saveState.embedding?.onOpen,
                            child: Text(AppLocalizations.of(context).open),
                          ),
                        ],
                        if (saveState.embedding != null) ...[
                          MenuItemButton(
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsLight.door,
                            ),
                            child: Text(AppLocalizations.of(context).exit),
                            onPressed: () async {
                              final embedding = saveState.embedding!;
                              if (embedding.isInternal) {
                                embedding.onExit?.call();
                                return;
                              }
                              final bloc = context.read<DocumentBloc>();
                              final documentState = bloc.state;
                              if (documentState is! DocumentLoaded) return;
                              sendEmbedMessage(
                                'exit',
                                await documentState.saveBytes(),
                              );
                            },
                          ),
                        ],
                      ],
                      style: MenuStyle(
                        shape: WidgetStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(floating ? 20 : 16),
                            ),
                          ),
                        ),
                        maximumSize: WidgetStateProperty.all(
                          Size(
                            (size.width - 32).clamp(100.0, 300.0),
                            (size.height - 70 - (padding?.bottom ?? 0) * 1.5)
                                .clamp(100.0, double.infinity),
                          ),
                        ),
                      ),
                      builder: (context, controller, child) => Align(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: IconButton(
                            icon: Image.asset(logoAsset),
                            style: IconButton.styleFrom(
                              shape: floating ? kFloatingEditorShape : null,
                              backgroundColor: controller.isOpen
                                  ? ColorScheme.of(context)
                                        .surfaceContainerHighest
                                  : null,
                            ),
                            tooltip: AppLocalizations.of(context).actions,
                            onPressed: controller.toggle,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
