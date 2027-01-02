part of 'handler.dart';

class _PenStroke {
  final String pageName, layer;
  final points = <PathPoint>[];
  final shapePoints = <Offset>[];
  Offset? lastPosition;
  Timer? timer;

  _PenStroke(this.pageName, this.layer);
}

class PenHandler extends Handler<PenTool> with ColoredHandler {
  bool _hideCursorWhileDrawing = false;
  final Map<int, PenElement> elements = {};
  final _strokes = <int, _PenStroke>{};
  final List<PenElement> _submittedElements = [];

  PenHandler(super.data);

  // Create foregrounds for rendering the PenRendere
  @override
  List<Renderer> createForegrounds(
    EditorController editorController,
    NoteData document,
    DocumentPage page,
    DocumentInfo info, [
    Area? currentArea,
  ]) => [...elements.values, ..._submittedElements]
      .map(
        (e) => e.points.length > 1
            ? PenRenderer(e.copyWith(id: createUniqueId()))
            : null,
      )
      .whereType<Renderer>()
      .toList();

  // Reset the input for the handler.
  @override
  void resetInput(DocumentBloc bloc) {
    submitElements(bloc, elements.keys.toList());
  }

  @override
  void onPageLeaving(DocumentBloc bloc, String? pageName) {
    if (pageName == null) {
      _cancelStrokes();
    } else {
      submitElements(bloc, elements.keys.toList(), leavingPage: pageName);
    }
    _submittedElements.clear();
  }

  void _cancelStrokes() {
    for (final stroke in _strokes.values) {
      stroke.timer?.cancel();
    }
    _strokes.clear();
    elements.clear();
  }

  @override
  void onPointerCancel(PointerCancelEvent event, EventContext context) {
    _strokes.remove(event.pointer)?.timer?.cancel();
    if (elements.remove(event.pointer) != null) context.refreshForegrounds();
  }

  @override
  void onPointerUp(PointerUpEvent event, EventContext context) {
    if (!elements.containsKey(event.pointer)) return;
    addPoint(
      context.buildContext,
      event.pointer,
      event.localPosition,
      context.viewportSize,
      getPressureOfEvent(event),
      event.kind,
      refresh: false,
    );
    submitElements(context.getDocumentBloc(), [event.pointer]);
  }

  DocumentBloc? _bloc;

  // Submit elements for processing and rendering.
  Future<void> submitElements(
    DocumentBloc bloc,
    List<int> indexes, {
    String? leavingPage,
  }) async {
    _bloc = bloc;
    final groups = <(String?, String?), List<PenElement>>{};
    for (final pointer in indexes) {
      final stroke = _strokes.remove(pointer);
      stroke?.timer?.cancel();
      final element = elements.remove(pointer);
      if (element == null) continue;
      final target = (
        leavingPage ?? stroke?.pageName ?? bloc.state.pageName,
        stroke?.layer ?? bloc.state.currentLayer,
      );
      (groups[target] ??= []).add(element);
    }
    if (groups.isEmpty) return;
    for (final entry in groups.entries) {
      final (pageName, layer) = entry.key;
      if (pageName == bloc.state.pageName && leavingPage == null) {
        _submittedElements.addAll(entry.value);
      }
      bloc.add(ElementsCreated(entry.value, pageName: pageName, layer: layer));
    }
    if (leavingPage == null) bloc.refresh(allowBake: false);
  }

  @override
  bool onRenderersCreated(DocumentPage page, List<Renderer> renderers) {
    if (_submittedElements.isEmpty) return false;
    final createdIds = renderers
        .map((renderer) => renderer.element)
        .whereType<PenElement>()
        .map((element) => element.id)
        .nonNulls
        .toSet();
    if (createdIds.isEmpty) return false;
    final previousLength = _submittedElements.length;
    _submittedElements.removeWhere((e) => createdIds.contains(e.id));
    final changed = previousLength != _submittedElements.length;
    if (changed && _submittedElements.isEmpty && elements.isEmpty) {
      unawaited(_bloc?.delayedBake());
    }
    return changed;
  }

  @override
  Future<void> onViewportUpdated(
    CameraViewport currentViewport,
    CameraViewport newViewport,
  ) async {
    if (_submittedElements.isEmpty) return;
    final submittedIds = _submittedElements.map((e) => e.id).nonNulls.toSet();
    final viewportIds = [
      ...newViewport.bakedElements,
      ...newViewport.unbakedElements,
    ].map((renderer) => renderer.element.id).nonNulls.toSet();
    // Renderer creation is the authoritative handoff from the foreground
    // preview to the document. A rapid sequence can produce an intermediate
    // viewport containing only some submitted strokes; clearing all previews
    // then makes the remaining strokes disappear until their events finish.
    if (submittedIds.intersection(viewportIds).isNotEmpty) return;
    _submittedElements.clear();
    await _bloc?.refresh(allowBake: false);
    // If already started a new element, we don't bake yet
    if (elements.isEmpty) {
      await _bloc?.delayedBake();
    }
  }

  // Add a point to the element.
  void addPoint(
    BuildContext context,
    int pointer,
    Offset localPos,
    Size viewportSize,
    double pressure,
    PointerDeviceKind kind, {
    bool refresh = true,
    bool shouldCreate = false,
  }) {
    final bloc = context.read<DocumentBloc>();
    final editorController = context.read<EditorController>();
    final transform = context.read<TransformCubit>().state;
    localPos = PointerManipulationHandler.calculatePointerPosition(
      editorController.toolCubit.state,
      localPos,
      viewportSize,
      transform,
    );
    final globalPos = transform.localToGlobal(localPos);
    if (!bloc.isInBounds(globalPos)) return;
    final state = bloc.state as DocumentLoadSuccess;
    final settings = context.read<SettingsCubit>().state;
    final penOnlyInput = editorController.inputCubit.effectivePenOnlyInput;
    if (penOnlyInput && (kind != .stylus && kind != .invertedStylus)) {
      return;
    }
    if (settings.ignorePressure == .always) {
      pressure = 1;
    }
    final element = elements[pointer];
    if (element == null && !shouldCreate) return;
    final stroke = _strokes[pointer] ??= _PenStroke(
      state.pageName,
      state.currentLayer,
    );
    if (stroke.lastPosition == localPos || stroke.pageName != state.pageName) {
      return;
    }
    stroke.lastPosition = localPos;
    final points = stroke.points;
    points.add(PathPoint.fromPoint(globalPos.toPoint(), pressure));
    if (element != null) {
      if (points.length == 2 && settings.ignorePressure == .first) {
        points[0] = points[0].copyWith(pressure: pressure);
      }
      elements[pointer] = element.copyWith(points: points);
    } else {
      final zoom = editorController.transformCubit.toolScale(
        zoomDependent: data.zoomDependent,
      );
      elements[pointer] = PenElement(
        id: createUniqueId(),
        zoom: transform.size,
        combineId: data.combinePaths ? data.id : null,
        collection: state.currentCollection,
        property: data.property.copyWith(
          strokeWidth: data.property.strokeWidth / zoom,
        ),
        points: points,
      );
    }
    if (refresh) unawaited(bloc.delayedRefreshForegrounds());
  }

  // This function is called when the pointer is pressed down.
  @override
  void onPointerDown(PointerDownEvent event, EventContext context) {
    final cubit = context.getEditorController();
    cubit.rendererCubit.cancelDelayedBake();
    changeStartedDrawing(context);
    _hideCursorWhileDrawing = context.getSettings().hideCursorWhileDrawing;
    if (cubit.inputCubit.moveEnabled &&
        event.kind != .stylus &&
        event.kind != .invertedStylus) {
      _cancelStrokes();
      context.refreshForegrounds();
      return;
    }
    elements.remove(event.pointer);
    _strokes.remove(event.pointer)?.timer?.cancel();
    addPoint(
      context.buildContext,
      event.pointer,
      event.localPosition,
      context.viewportSize,
      getPressureOfEvent(event),
      event.kind,
      shouldCreate: true,
    );
  }

  @override
  void onPointerMove(PointerMoveEvent event, EventContext context) {
    final stroke = _strokes[event.pointer];
    if (stroke == null) return;
    if (data.shapeDetectionEnabled &&
        stroke.shapePoints.lastOrNull != event.localPosition) {
      stroke.shapePoints.add(event.localPosition);
      stroke.timer?.cancel();
      stroke.timer = Timer(
        Duration(milliseconds: (data.shapeDetectionTime * 1000).round()),
        () => _tickShapeDetection(event.pointer, context),
      );
    }
    addPoint(
      context.buildContext,
      event.pointer,
      event.localPosition,
      context.viewportSize,
      getPressureOfEvent(event),
      event.kind,
    );
  }

  void showMessage(EventContext context, String recognizedShape) {
    // show SnackBar with recognized shape
    ScaffoldMessenger.of(context.buildContext).showSnackBar(
      SnackBar(
        width: MediaQuery.sizeOf(context.buildContext).width * 0.1,
        behavior: SnackBarBehavior.floating,
        content: Text(textAlign: .center, recognizedShape),
        duration: const Duration(milliseconds: 300),
      ),
    );
  }

  // Detects shapes and draws them
  void _tickShapeDetection(int pointer, EventContext context) {
    final stroke = _strokes[pointer];
    if (stroke == null || stroke.pageName != context.getState()?.pageName) {
      return;
    }
    final points = stroke.shapePoints;
    final element = elements[pointer];
    if (element == null || points.length > 600 || points.isEmpty) {
      return;
    }

    final transform = context.getCameraTransform();
    final creationTransform = CameraTransform(
      transform.pixelRatio,
      transform.position.rotate(Offset.zero, transform.rotation),
      transform.size,
    );
    // Create recognizeUnistroke
    final recognized = recognizeUnistroke(points);
    final currentCollection = element.collection;

    if (recognized == null) {
      return;
    }
    PadElement? shapeElement;
    switch (recognized.name) {
      case .line:
        double startX = points.first.dx;
        double startY = points.first.dy;
        double endX = points.last.dx;
        double endY = points.last.dy;

        Point<double> firstPosition = Point(startX, startY);
        Point<double> secondPosition = Point(endX, endY);

        // Convert coordinates from the document coordinate system to the view coordinate system
        Offset firstPositionInView = creationTransform.localToGlobal(
          firstPosition.toOffset(),
        );
        Offset secondPositionInView = creationTransform.localToGlobal(
          secondPosition.toOffset(),
        );

        // Create new shape element
        shapeElement = PadElement.shape(
          id: createUniqueId(),
          firstPosition: firstPositionInView.toPoint(),
          secondPosition: secondPositionInView.toPoint(),
          property: ShapeProperty(
            shape: const LineShape(),
            paint: data.property.paint,
            strokeWidth: element.property.strokeWidth,
          ),
          collection: currentCollection,
        );

        // Show dialog
        showMessage(context, AppLocalizations.of(context.buildContext).line);
      case .circle:
        // Calculate the center of the circle as the average of the points
        double centerX =
            points.map((p) => p.dx).reduce((a, b) => a + b) / points.length;
        double centerY =
            points.map((p) => p.dy).reduce((a, b) => a + b) / points.length;
        Offset center = .new(centerX, centerY);

        // Calculate the radius as the average of the distances of the points from the center
        double radius =
            points.map((p) => (p - center).distance).reduce((a, b) => a + b) /
            points.length;

        Point<double> firstPosition = Point<double>(
          center.dx - radius,
          center.dy - radius,
        );
        Point<double> secondPosition = Point<double>(
          center.dx + radius,
          center.dy + radius,
        );

        // Convert coordinates from the document coordinate system to the view coordinate system
        Offset firstPositionInView = creationTransform.localToGlobal(
          firstPosition.toOffset(),
        );
        Offset secondPositionInView = creationTransform.localToGlobal(
          secondPosition.toOffset(),
        );

        // Create new ShapeElement
        shapeElement = PadElement.shape(
          id: createUniqueId(),
          firstPosition: firstPositionInView.toPoint(),
          secondPosition: secondPositionInView.toPoint(),
          property: ShapeProperty(
            shape: const CircleShape(),
            paint: data.property.paint,
            strokeWidth: element.property.strokeWidth,
          ),
          collection: currentCollection,
        );

        // Show dialog
        showMessage(context, AppLocalizations.of(context.buildContext).circle);
      case .rectangle:
        double minX = points.map((p) => p.dx).reduce(min);
        double maxX = points.map((p) => p.dx).reduce(max);
        double minY = points.map((p) => p.dy).reduce(min);
        double maxY = points.map((p) => p.dy).reduce(max);

        Point<double> firstPosition = Point(minX, minY);
        Point<double> secondPosition = Point(maxX, maxY);

        // Convert coordinates from the document coordinate system to the view coordinate system
        Offset firstPositionInView = creationTransform.localToGlobal(
          firstPosition.toOffset(),
        );
        Offset secondPositionInView = creationTransform.localToGlobal(
          secondPosition.toOffset(),
        );

        // Create new ShapeElement
        shapeElement = PadElement.shape(
          id: createUniqueId(),
          firstPosition: firstPositionInView.toPoint(),
          secondPosition: secondPositionInView.toPoint(),
          property: ShapeProperty(
            shape: const RectangleShape(),
            paint: data.property.paint,
            strokeWidth: element.property.strokeWidth,
          ),
          collection: currentCollection,
        );
      case .triangle:
        double minX = points.map((p) => p.dx).reduce(min);
        double maxX = points.map((p) => p.dx).reduce(max);
        double minY = points.map((p) => p.dy).reduce(min);
        double maxY = points.map((p) => p.dy).reduce(max);

        Point<double> firstPosition = Point(minX, minY);
        Point<double> secondPosition = Point(maxX, maxY);

        // Convert coordinates from the document coordinate system to the view coordinate system
        Offset firstPositionInView = creationTransform.localToGlobal(
          firstPosition.toOffset(),
        );
        Offset secondPositionInView = creationTransform.localToGlobal(
          secondPosition.toOffset(),
        );

        // Create new ShapeElement
        shapeElement = PadElement.shape(
          id: createUniqueId(),
          firstPosition: firstPositionInView.toPoint(),
          secondPosition: secondPositionInView.toPoint(),
          property: ShapeProperty(
            shape: const TriangleShape(),
            paint: data.property.paint,
            strokeWidth: element.property.strokeWidth,
          ),
          collection: currentCollection,
        );
      default:
    }
    if (shapeElement != null) {
      // Add element on document
      context.getDocumentBloc().add(
        ElementsCreated(
          [orientCreatedElement(shapeElement, transform.rotation)],
          pageName: stroke.pageName,
          layer: stroke.layer,
        ),
      );

      elements.remove(pointer);
      _strokes.remove(pointer);
      context.refresh();
    }
    // Reset the points list for the next shape detection
    points.clear();
  }

  @override
  void onScaleStartAbort(ScaleStartDetails details, EventContext context) {
    _cancelStrokes();
    context.refresh();
  }

  @override
  void dispose(DocumentBloc bloc) {
    _cancelStrokes();
    _submittedElements.clear();
    _bloc = null;
  }

  @override
  SRGBColor getColor() => data.property.paint.previewColor;

  @override
  PenTool setColor(SRGBColor color) => data.copyWith(
    property: data.property.copyWith(
      paint: ElementPaint.solid(
        color: color.withValues(a: getColor().a),
        blur: data.property.paint.blur,
      ),
    ),
  );

  @override
  double getStrokeWidth() => data.property.strokeWidth;

  @override
  PenTool setStrokeWidth(double width) =>
      data.copyWith(property: data.property.copyWith(strokeWidth: width));

  @override
  MouseCursor get cursor => (_hideCursorWhileDrawing && elements.isNotEmpty)
      ? SystemMouseCursors.none
      : SystemMouseCursors.precise;

  @override
  Map<String, RendererState> get rendererStates => Map.fromEntries(
    _submittedElements.map((e) => MapEntry(e.id!, RendererState.hidden)),
  );
}
