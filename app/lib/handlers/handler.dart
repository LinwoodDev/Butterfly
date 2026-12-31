import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui';

import 'package:animations/animations.dart';
import 'package:butterfly/actions/label.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/api/open.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/dialogs/area/context.dart';
import 'package:butterfly/dialogs/collections.dart';
import 'package:butterfly/dialogs/elements.dart';
import 'package:butterfly/dialogs/export/batch.dart';
import 'package:butterfly/helpers/element.dart';
import 'package:butterfly/helpers/page.dart';
import 'package:butterfly/helpers/point.dart';
import 'package:butterfly/helpers/rect.dart';
import 'package:butterfly/models/cursor.dart';
import 'package:butterfly/renderers/foregrounds/area.dart';
import 'package:butterfly/renderers/foregrounds/select.dart';
import 'package:butterfly/services/export.dart';
import 'package:butterfly/views/toolbar/polygon.dart';
import 'package:butterfly/visualizer/tool.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_text.dart' as text;
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:image/image.dart' as img;
import 'package:lw_sysapi/lw_sysapi.dart';
import 'package:material_leap/material_leap.dart';
import 'package:barcode/barcode.dart' hide BarcodeType;

import 'package:pdfrx_plus/pdfrx_plus.dart'
    show PdfAnnotationType, PdfPageTextRange;
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../actions/paste.dart';
import '../actions/select.dart';
import '../actions/full_screen.dart';
import '../api/save.dart';
import '../cubits/editor_controller.dart';
import '../dialogs/import/camera.dart';
import '../models/label.dart';
import '../models/viewport.dart';
import '../renderers/cursors/eraser.dart';
import '../renderers/cursors/label.dart';
import '../renderers/renderer.dart';
import '../selections/selection.dart';
import '../services/pdf_annotations.dart';
import '../services/logger.dart';
import '../services/asset.dart';
import '../services/import.dart';
import '../theme.dart';
import '../views/toolbar/color.dart';
import '../views/toolbar/components.dart';
import '../views/toolbar/label.dart';
import '../views/toolbar/presentation/toolbar.dart';
import '../views/toolbar/view.dart' show kToolbarSmall;
import '../widgets/context_menu.dart';

import 'package:one_dollar_unistroke_recognizer/one_dollar_unistroke_recognizer.dart';

part 'mixins.dart';

part 'area.dart';
part 'asset.dart';
part 'barcode.dart';
part 'eraser.dart';
part 'export.dart';
part 'full_screen.dart';
part 'hand.dart';
part 'import.dart';
part 'label.dart';
part 'laser.dart';
part 'collection.dart';
part 'pen.dart';
part 'pdf_page.dart';
part 'eye_dropper.dart';
part 'presentation.dart';
part 'redo.dart';
part 'ruler.dart';
part 'grid.dart';
part 'polygon.dart';
part 'select.dart';
part 'shape.dart';
part 'table.dart';
part 'spacer.dart';
part 'stamp.dart';
part 'texture.dart';
part 'undo.dart';

@immutable
class EventContext {
  final BuildContext buildContext;
  final Size viewportSize;
  final bool isShiftPressed, isAltPressed, isCtrlPressed;

  const EventContext(
    this.buildContext,
    this.viewportSize,
    this.isShiftPressed,
    this.isAltPressed,
    this.isCtrlPressed,
  );

  DocumentBloc getDocumentBloc() => BlocProvider.of<DocumentBloc>(buildContext);
  DocumentLoadSuccess? getState() {
    final state = getDocumentBloc().state;
    if (state is! DocumentLoadSuccess) {
      return null;
    }
    return state;
  }

  DocumentPresentationState? getPresentationState() {
    final state = getDocumentBloc().state;
    if (state is! DocumentPresentationState) {
      return null;
    }
    return state;
  }

  void addDocumentEvent(DocumentEvent event) => getDocumentBloc().add(event);
  double get devicePixelRatio => MediaQuery.devicePixelRatioOf(buildContext);

  TransformCubit getTransformCubit() =>
      BlocProvider.of<TransformCubit>(buildContext);

  CameraTransform getCameraTransform() => getTransformCubit().state;

  EditorController getEditorController() =>
      buildContext.read<EditorController>();

  RendererRuntimeState getRendererState() =>
      buildContext.read<RendererCubit>().state;

  ToolRuntimeState getToolState() => buildContext.read<ToolCubit>().state;

  EditorInputState getInputState() =>
      buildContext.read<EditorInputCubit>().state;

  EditorViewState getViewState() => buildContext.read<EditorViewCubit>().state;

  Future<void> refresh({bool allowBake = true}) =>
      getDocumentBloc().refresh(allowBake: allowBake);

  /// Lightweight refresh that only updates foregrounds without rebaking.
  /// Use this when handler internal state changes but document hasn't changed.
  Future<void> refreshForegrounds() => getDocumentBloc().refreshForegrounds();

  /// Ultra-lightweight update for cursor changes only.
  void updateCursor(MouseCursor cursor) =>
      getDocumentBloc().updateCursor(cursor);

  SettingsCubit getSettingsCubit() =>
      BlocProvider.of<SettingsCubit>(buildContext);
  ButterflySettings getSettings() => getSettingsCubit().state;

  Future<void> bake({
    Size? viewportSize,
    double? pixelRatio,
    bool reset = false,
  }) => getDocumentBloc().bake(
    pixelRatio: pixelRatio,
    viewportSize: viewportSize,
    reset: reset,
  );

  Future<void> delayedBake({
    Size? viewportSize,
    double? pixelRatio,
    bool reset = false,
    bool testTransform = false,
  }) => getDocumentBloc().delayedBake(
    pixelRatio: pixelRatio,
    viewportSize: viewportSize,
    reset: reset,
    testTransform: testTransform,
  );

  List<BlocProvider> getProviders() => [
    BlocProvider<DocumentBloc>.value(value: getDocumentBloc()),
    BlocProvider<TransformCubit>.value(value: getTransformCubit()),
    BlocProvider<SettingsCubit>.value(value: getSettingsCubit()),
  ];

  Map<Type, Action<Intent>> getActions() =>
      buildContext.findAncestorWidgetOfExactType<Actions>()?.actions ?? {};

  ImportService getImportService() => buildContext.read<ImportService>();
  ExportService getExportService() => buildContext.read<ExportService>();

  ClipboardManager getClipboardManager() =>
      buildContext.read<ClipboardManager>();

  CameraViewport getCameraViewport() => getRendererState().cameraViewport;

  NoteData? getData() => getState()?.data;

  DocumentPage? getPage() => getState()?.page;
  DocumentInfo? getInfo() => getState()?.info;

  ButterflyFileSystem getFileSystem() =>
      buildContext.read<ButterflyFileSystem>();
}

enum ToolStatus { normal, disabled, selected }

enum SelectState { normal, none, toggle }

abstract class Handler<T> {
  T data;

  Handler(this.data);

  /// Whether this handler can keep its state for new data of the same type.
  bool canReuse(T next) => true;

  FutureOr<SelectState> onSelected(
    BuildContext context, [
    bool wasAdded = true,
  ]) => SelectState.normal;

  List<Renderer> createForegrounds(
    EditorController editorController,
    NoteData document,
    DocumentPage page,
    DocumentInfo info, [
    Area? currentArea,
  ]) => [];

  bool get setupForegrounds => true;

  bool onRendererUpdated(
    DocumentPage page,
    Renderer old,
    List<Renderer> updated,
  ) => false;

  bool onRenderersCreated(DocumentPage page, List<Renderer> renderers) => false;

  void onRenderersReloaded(
    DocumentPage page,
    List<Renderer<PadElement>> renderers,
  ) {}

  void onDocumentUpdated(
    DocumentLoadSuccess state,
    DocumentLoadSuccess? oldState,
  ) {}

  void onDocumentRestored(DocumentBloc bloc) {}

  FutureOr<void> onPointerDown(PointerDownEvent event, EventContext context) {}

  void onPointerCancel(PointerCancelEvent event, EventContext context) {}

  FutureOr<void> onPointerMove(PointerMoveEvent event, EventContext context) {}

  FutureOr<void> onPointerUp(PointerUpEvent event, EventContext context) {}

  void onPointerHover(PointerHoverEvent event, EventContext context) {}

  void onPointerExit(PointerExitEvent event, EventContext context) {}

  void onTapUp(TapUpDetails details, EventContext context) {}

  void onTapDown(TapDownDetails details, EventContext context) {}

  void onSecondaryTapUp(TapUpDetails details, EventContext context) {}

  void onContextMenu(Offset localPosition, EventContext context) =>
      onSecondaryTapUp(
        TapUpDetails(localPosition: localPosition, kind: .mouse),
        context,
      );

  void onSecondaryTapDown(TapDownDetails details, EventContext context) {}

  void onLongPressMoveUpdate(
    LongPressMoveUpdateDetails details,
    EventContext context,
  ) {}

  void onLongPressEnd(LongPressEndDetails details, EventContext context) {}

  bool onScaleStart(ScaleStartDetails details, EventContext context) => true;

  void onScaleStartAbort(ScaleStartDetails details, EventContext context) {}

  void onScaleUpdate(ScaleUpdateDetails details, EventContext context) {}

  void onScaleEnd(ScaleEndDetails details, EventContext context) {}

  void onLongPressStart(
    LongPressStartDetails details,
    EventContext eventContext,
  ) {}

  void onViewportUpdated(
    CameraViewport currentViewport,
    CameraViewport newViewport,
  ) {}

  void onLongPressDown(LongPressDownDetails details, EventContext context) {}

  bool canChange(PointerDownEvent event, EventContext context) => true;

  bool handlesRepeatedTap(PointerDownEvent event, EventContext context) =>
      false;

  FutureOr<void> resetInput(DocumentBloc bloc) {}

  ToolStatus getStatus(DocumentBloc bloc) => .normal;

  PhosphorIconData? getIcon(DocumentBloc bloc) => null;

  static Handler fromDocument(DocumentInfo info, int index) {
    final tool = info.tools[index];
    return Handler.fromTool(tool);
  }

  static Handler<T> fromTool<T extends Tool>(T tool) {
    return switch (tool) {
      HandTool() => HandHandler(tool),
      SelectTool() => SelectHandler(tool),
      ImportTool() => ImportHandler(tool),
      UndoTool() => UndoHandler(tool),
      RedoTool() => RedoHandler(tool),
      LabelTool() => LabelHandler(tool),
      PenTool() => PenHandler(tool),
      EraserTool() => EraserHandler(tool),
      CollectionTool() => CollectionHandler(tool),
      AreaTool() => AreaHandler(tool),
      LaserTool() => LaserHandler(tool),
      ShapeTool() => ShapeHandler(tool),
      TableTool() => TableHandler(tool),
      StampTool() => StampHandler(tool),
      PresentationTool() => PresentationHandler(tool),
      SpacerTool() => SpacerHandler(tool),
      FullScreenTool() => FullScreenHandler(tool),
      TextureTool() => TextureHandler(tool),
      AssetTool() => AssetHandler(tool),
      EyeDropperTool() => EyeDropperHandler(tool),
      ExportTool() => ExportHandler(tool),
      GridTool() => GridHandler(tool),
      RulerTool() => RulerHandler(tool),
      BarcodeTool() => BarcodeHandler(tool),
      PolygonTool() => PolygonHandler(tool),
    } as Handler<T>;
  }

  FutureOr<PreferredSizeWidget?> getToolbar(DocumentBloc bloc) => null;

  List<Widget> getRuntimeProperties(BuildContext context) => const [];

  Map<String, RendererState> get rendererStates => const {};

  /// Whether this handler has an active text input session.
  bool get isEditingText => false;

  void dispose(DocumentBloc bloc) {}

  @mustCallSuper
  Map<Type, Action<Intent>> getActions(BuildContext context) => {
    PasteTextIntent: CallbackAction<PasteTextIntent>(
      onInvoke: (intent) => Actions.maybeInvoke(context, PasteIntent()),
    ),
    SelectAllTextIntent: CallbackAction<SelectAllTextIntent>(
      onInvoke: (intent) => Actions.maybeInvoke(context, SelectAllIntent()),
    ),
  };

  MouseCursor? get cursor => null;
}

double getPressureOfEvent(PointerEvent event) {
  var range = event.pressureMax - event.pressureMin;
  if (range <= 0) range = 1;
  final pressure = event.kind == .stylus || event.kind == .invertedStylus
      ? (event.pressure - event.pressureMin) / range
      : 0.5;
  if (pressure.isNaN || pressure <= 0) return 0.5;
  return pressure;
}

extension ToolHandler<T extends Tool> on Handler<T> {
  void changeTool(DocumentBloc bloc, T newTool) {
    final state = bloc.state;
    if (state is! DocumentLoadSuccess) return;
    bloc.add(ToolsChanged([newTool]));
  }
}
