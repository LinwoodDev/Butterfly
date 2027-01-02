part of 'handler.dart';

mixin ColoredHandler<T extends Tool> on Handler<T> {
  SRGBColor getColor();
  T setColor(SRGBColor color);
  double? getStrokeWidth() => null;
  T setStrokeWidth(double width) => data;
  List<Widget> getToolbarActions(DocumentBloc bloc) => const [];

  bool _startedDrawing = false;

  void changeStartedDrawing(EventContext context) {
    if (_startedDrawing) return;
    _startedDrawing = true;
    context.getEditorController().toolCubit.refreshToolbar(
      context.getDocumentBloc(),
    );
  }

  @override
  PreferredSizeWidget? getToolbar(DocumentBloc bloc) {
    final visiblity = bloc.state.settingsCubit.state.simpleToolbarVisibility;
    if (visiblity == .hide || (_startedDrawing && visiblity == .temporary)) {
      return null;
    }
    return ColorToolbarView(
      actions: getToolbarActions(bloc),
      color: getColor(),
      onChanged: (value) => changeToolColor(bloc, value),
      onEyeDropper: (context) {
        bloc.editorController.toolCubit.changeTemporaryHandler(
          context,
          bloc.editorController,
          EyeDropperTool(),
          bloc: bloc,
          temporaryState: TemporaryState.removeAfterRelease,
        );
      },
      strokeWidth: getStrokeWidth(),
      onStrokeWidthChanged: (value) => changeToolStrokeWidth(bloc, value),
    );
  }

  void changeToolColor(DocumentBloc bloc, SRGBColor value) =>
      changeTool(bloc, setColor(value));

  void changeToolStrokeWidth(DocumentBloc bloc, double value) =>
      changeTool(bloc, setStrokeWidth(value));
}

mixin HandlerWithCursor<T> on Handler<T> {
  Offset? _currentPos;

  Renderer createCursor(Offset position);

  @mustCallSuper
  @override
  List<Renderer> createForegrounds(
    EditorController editorController,
    NoteData document,
    DocumentPage page,
    DocumentInfo info, [
    Area? currentArea,
  ]) {
    final renderers = super.createForegrounds(
      editorController,
      document,
      page,
      info,
    );
    if (_currentPos != null) {
      renderers.add(createCursor(_currentPos!));
    }
    return renderers;
  }

  @mustCallSuper
  @override
  void onPointerMove(PointerMoveEvent event, EventContext context) {
    _currentPos = event.localPosition;
    context.getDocumentBloc().delayedRefreshForegrounds();
  }

  @mustCallSuper
  @override
  void onPointerHover(PointerHoverEvent event, EventContext context) {
    _currentPos = event.localPosition;
    context.getDocumentBloc().delayedRefreshForegrounds();
  }

  @override
  void onPointerExit(PointerExitEvent event, EventContext context) {
    if (_currentPos == null) return;
    _currentPos = null;
    context.refreshForegrounds();
  }
}

abstract class PastingHandler<T> extends Handler<T> {
  Offset? _firstPos;
  Offset? _secondPos;
  Offset? _hoverPos;
  double _creationRotation = 0;
  Future<void>? _prepareFuture;
  bool _aspectRatio = false, _center = false;
  String _currentCollection = '';
  String? _creationPage, _creationLayer;

  bool _startedDrawing = false;
  bool get startedDrawing => _startedDrawing;

  PastingHandler(super.data);

  @override
  List<Renderer> createForegrounds(
    EditorController editorController,
    NoteData document,
    DocumentPage page,
    DocumentInfo info, [
    Area? currentArea,
  ]) => [
    if (_firstPos != null && _secondPos != null)
      ...getTransformed(editorController).map((e) => Renderer.fromInstance(e)),
    if (_firstPos == null && showHoverPreview && _hoverPos != null)
      ..._orientElements(
        transformElements(
          Rect.fromPoints(_hoverPos!, _hoverPos!),
          _currentCollection,
          editorController,
        ),
      ).map(Renderer.fromInstance),
  ];

  List<PadElement> transformElements(
    Rect rect,
    String collection,
    EditorController cubit,
  );

  @protected
  FutureOr<void> preparePaste(EventContext context) {}

  Future<void> _preparePaste(EventContext context) =>
      _prepareFuture ??= Future.sync(() => preparePaste(context));

  bool get shouldNormalize => true;

  List<PadElement> getTransformed(EditorController cubit) {
    final first = _firstPos;
    final rawSecond = _secondPos;
    if (first == null || rawSecond == null) return [];
    final second = constrainPosition(first, rawSecond, _aspectRatio);
    double top, left, bottom, right;
    if (shouldNormalize) {
      top = min(first.dy, second.dy);
      left = min(first.dx, second.dx);
      bottom = max(first.dy, second.dy);
      right = max(first.dx, second.dx);
    } else {
      top = first.dy;
      left = first.dx;
      bottom = second.dy;
      right = second.dx;
    }
    final horizontalDirection = right >= left ? 1 : -1;
    final verticalDirection = bottom >= top ? 1 : -1;
    var width = (right - left).abs();
    var height = (bottom - top).abs();
    final aspectRatio = getAspectRatio(_aspectRatio);
    final fixedHeight = constraintedHeight != 0;
    final fixedWidth = constraintedWidth != 0;
    if (fixedHeight) height = constraintedHeight;
    if (fixedWidth) width = constraintedWidth;
    if (aspectRatio != 0 && !(fixedHeight && fixedWidth)) {
      // Keep the fixed side or expand the drag to contain both endpoints.
      if (fixedHeight || (!fixedWidth && width < height * aspectRatio)) {
        width = aspectRatio * height;
      } else {
        height = width / aspectRatio;
      }
    }
    right = left + width * horizontalDirection;
    bottom = top + height * verticalDirection;
    if (_center) {
      top -= height * verticalDirection;
      left -= width * horizontalDirection;
    }
    final rect = Rect.fromLTRB(left, top, right, bottom);
    return _orientElements(transformElements(rect, _currentCollection, cubit));
  }

  // Construct in viewport-aligned axes, then rotate the whole result back into
  // document space. This also preserves the layout of multi-element stamps.
  List<PadElement> _orientElements(List<PadElement> elements) => elements
      .map((element) => orientCreatedElement(element, _creationRotation))
      .toList();

  Offset _getGlobalPosition(Offset localPosition, EventContext context) {
    final transform = context.getCameraTransform();
    var localPos = localPosition;
    final currentIndex = context.getToolState();
    final viewportSize = context.viewportSize;
    localPos = PointerManipulationHandler.calculatePointerPosition(
      currentIndex,
      localPos,
      viewportSize,
      transform,
    );
    return transform.localToGlobal(localPos);
  }

  void _updateElement(
    Offset localPosition,
    EventContext context, [
    bool first = false,
  ]) {
    _startedDrawing = true;
    final globalPos = _getGlobalPosition(localPosition, context);
    if (!context.getDocumentBloc().isInBounds(globalPos)) return;
    if (first) {
      final state = context.getState();
      _creationPage = state?.pageName;
      _creationLayer = state?.currentLayer;
      _currentCollection = state?.currentCollection ?? '';
      _creationRotation = context.getCameraTransform().rotation;
      _firstPos = globalPos.rotate(Offset.zero, _creationRotation);
    }
    if (!first && _firstPos == null) return;
    if (!first && _creationPage != context.getState()?.pageName) return;
    _secondPos = globalPos.rotate(Offset.zero, _creationRotation);
    _hoverPos = null;
    _aspectRatio = context.isShiftPressed;
    _center = context.isAltPressed ^ drawFromCenter;
    context.refreshForegrounds();
  }

  @override
  void onPointerHover(PointerHoverEvent event, EventContext context) {
    if (!showHoverPreview || _firstPos != null) return;
    _creationRotation = context.getCameraTransform().rotation;
    _hoverPos = _getGlobalPosition(
      event.localPosition,
      context,
    ).rotate(Offset.zero, _creationRotation);
    _currentCollection = context.getState()?.currentCollection ?? '';
    unawaited(_preparePaste(context).then((_) => context.refreshForegrounds()));
    context.refreshForegrounds();
  }

  @override
  @mustCallSuper
  Future<void> onTapUp(TapUpDetails details, EventContext context) async {
    _firstPos = null;
    _secondPos = null;
    _updateElement(details.localPosition, context, true);
    await _preparePaste(context);
    _createElements(context.getDocumentBloc(), context);
  }

  @override
  @mustCallSuper
  bool onScaleStart(ScaleStartDetails details, EventContext context) {
    unawaited(_preparePaste(context).then((_) => context.refreshForegrounds()));
    _updateElement(details.localFocalPoint, context, true);
    return true;
  }

  @override
  @mustCallSuper
  void onScaleUpdate(ScaleUpdateDetails details, EventContext context) {
    _updateElement(details.localFocalPoint, context);
  }

  @override
  @mustCallSuper
  void onScaleEnd(ScaleEndDetails details, EventContext context) async {
    await _preparePaste(context);
    _createElements(context.getDocumentBloc(), context);
  }

  @override
  void onPageLeaving(DocumentBloc bloc, String? pageName) {
    if (_creationPage == bloc.state.pageName) {
      _creationPage = pageName;
      if (pageName == null) _firstPos = _secondPos = null;
    }
    _hoverPos = null;
  }

  void _createElements(DocumentBloc bloc, EventContext context) {
    final elements = getTransformed(bloc.editorController);
    _firstPos = null;
    _secondPos = null;
    if (elements.isEmpty) return;
    bloc.add(
      ElementsCreated(elements, pageName: _creationPage, layer: _creationLayer),
    );
    context.refresh();
  }

  @override
  void onPointerCancel(PointerCancelEvent event, EventContext context) =>
      _cancelDrag(context);

  @override
  void onScaleStartAbort(ScaleStartDetails details, EventContext context) =>
      _cancelDrag(context);

  @mustCallSuper
  void _cancelDrag(EventContext context) {
    _firstPos = null;
    _secondPos = null;
    context.refreshForegrounds();
  }

  double get constraintedAspectRatio => 0;
  double get constraintedWidth => 0;
  double get constraintedHeight => 0;
  bool get drawFromCenter => false;
  bool get showHoverPreview => false;

  @protected
  Offset constrainPosition(Offset first, Offset second, bool modifierActive) =>
      second;

  @protected
  double getAspectRatio(bool modifierActive) {
    final aspectRatio = constraintedAspectRatio;
    if (!modifierActive) return aspectRatio;
    return aspectRatio == 0 ? 1 : 0;
  }

  bool get currentlyPasting => _firstPos != null && _secondPos != null;
}

mixin PointerManipulationHandler<T> on Handler<T> {
  Offset getPointerPosition(
    Offset position,
    Size viewportSize, [
    CameraTransform transform = const .new(),
  ]) {
    return position;
  }

  static Offset calculatePointerPosition(
    ToolRuntimeState index,
    Offset position,
    Size viewportSize, [
    CameraTransform transform = const .new(),
  ]) {
    return index.toggleableHandlers.values
        .whereType<PointerManipulationHandler>()
        .fold(
          position,
          (pos, handler) =>
              handler.getPointerPosition(pos, viewportSize, transform),
        );
  }
}

/// Converts viewport-aligned creation geometry into document coordinates.
PadElement orientCreatedElement(PadElement element, double viewportRotation) {
  if (viewportRotation == 0) return element;
  final renderer = Renderer.fromInstance(element);
  final center = renderer.rect?.center ?? Offset.zero;
  return renderer
          .transform(
            position: center.rotate(Offset.zero, -viewportRotation) - center,
            rotation: -viewportRotation * 180 / pi,
          )
          ?.element ??
      element;
}
