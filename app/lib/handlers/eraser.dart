part of 'handler.dart';

/// Returns the surviving stroke fragments, or null when nothing was erased.
/// Sweep a circle from [from] to [center]. Only intersections add points,
/// preserving the original samples and pressure on untouched segments.
@visibleForTesting
List<List<PathPoint>>? cutPenPointsForEraser(
  List<PathPoint> points,
  Offset center,
  double radius, {
  Offset? from,
  Offset Function(Offset)? transform,
}) {
  if (points.isEmpty ||
      radius <= 0 ||
      !radius.isFinite ||
      !center.dx.isFinite ||
      !center.dy.isFinite ||
      (from != null && !from.isFinite)) {
    return null;
  }
  final radiusSquared = radius * radius;
  final sweep = (from ?? center) - center;
  final distance = sweep.distance;
  final axis = distance == 0 ? Offset.zero : sweep / distance;
  bool outside(double x, double y) {
    var dx = x - center.dx;
    var dy = y - center.dy;
    if (distance > 0) {
      final along = (dx * axis.dx + dy * axis.dy).clamp(0.0, distance);
      dx -= along * axis.dx;
      dy -= along * axis.dy;
    }
    return dx * dx + dy * dy >= radiusSquared;
  }

  PathPoint interpolate(PathPoint start, PathPoint end, double t) {
    if (t <= 0) return start;
    if (t >= 1) return end;
    return PathPoint(
      start.x + (end.x - start.x) * t,
      start.y + (end.y - start.y) * t,
      start.pressure + (end.pressure - start.pressure) * t,
    );
  }

  final paths = <List<PathPoint>>[];
  var path = <PathPoint>[];
  // Measure intersections in document space, but interpolate the original
  // samples so fragments retain the stroke's local geometry and pressure.
  final first = transform?.call(points.first.toOffset());
  var endX = first?.dx ?? points.first.x;
  var endY = first?.dy ?? points.first.y;
  var changed = !outside(endX, endY);
  if (!changed) path.add(points.first);
  for (var i = 1; i < points.length; i++) {
    final start = points[i - 1];
    final end = points[i];
    final startX = endX;
    final startY = endY;
    final projected = transform?.call(end.toOffset());
    endX = projected?.dx ?? end.x;
    endY = projected?.dy ?? end.y;
    final dx = endX - startX;
    final dy = endY - startY;
    final length = sqrt(dx * dx + dy * dy);
    if (length == 0) {
      if (outside(endX, endY)) path.add(end);
      continue;
    }

    // Project onto the segment's unit direction to avoid subtracting the two
    // large, nearly equal terms of the quadratic discriminant on long strokes.
    final ux = dx / length;
    final uy = dy / length;
    var enter = double.infinity;
    var exit = double.negativeInfinity;
    void includeCap(Offset cap) {
      final cx = cap.dx - startX;
      final cy = cap.dy - startY;
      final along = cx * ux + cy * uy;
      final perpendicular = cx * uy - cy * ux;
      final halfChordSquared = radiusSquared - perpendicular * perpendicular;
      if (halfChordSquared <= 0) return;
      final halfChord = sqrt(halfChordSquared);
      enter = min(enter, (along - halfChord) / length);
      exit = max(exit, (along + halfChord) / length);
    }

    includeCap(center);
    if (from != null && distance > 0) {
      includeCap(from);
      // The sweep is convex. The outermost intersections of the two end
      // circles and the straight sides bound one continuous cut.
      final across = dx * axis.dy - dy * axis.dx;
      if (across != 0) {
        final x = startX - center.dx;
        final y = startY - center.dy;
        final offset = x * axis.dy - y * axis.dx;
        void includeSide(double side) {
          final t = (side - offset) / across;
          final along = (x + t * dx) * axis.dx + (y + t * dy) * axis.dy;
          if (along < 0 || along > distance) return;
          enter = min(enter, t);
          exit = max(exit, t);
        }

        includeSide(-radius);
        includeSide(radius);
      }
    }
    enter = max(0.0, enter);
    exit = min(1.0, exit);
    if (enter >= exit) {
      path.add(end);
      continue;
    }

    changed = true;
    if (enter > 0) path.add(interpolate(start, end, enter));
    // A lone boundary point would render as a fresh dot after a cut.
    if (path.length > 1) paths.add(path);
    path = <PathPoint>[];
    if (exit < 1) path.add(interpolate(start, end, exit));
    if (outside(endX, endY)) path.add(end);
  }
  if (!changed) return null;
  if (path.length > 1) paths.add(path);
  return paths;
}

// Each gesture owns its queue so cancelled work cannot clear a new gesture's
// pending moves when it finishes.
class _EraserGesture {
  bool cancelled = false;
  bool released = false;
  Future<void>? running;
  final queued =
      QueueList<({Offset position, EventContext context, bool force})>();
  Offset? lastErased;

  void cancel() {
    cancelled = true;
    queued.clear();
  }
}

class EraserHandler extends Handler<EraserTool> {
  int? _pointer;
  bool _submittedPathErase = false;
  _EraserGesture _gesture = _EraserGesture();
  bool _disposed = false;
  Offset? _currentPos;
  final Map<String, List<PenElement>> _pendingChanges = {};
  final Set<String> _erased = {};
  DocumentBloc? _bloc;

  EraserHandler(super.data);

  @override
  Future<void> onPointerDown(
    PointerDownEvent event,
    EventContext context,
  ) async {
    super.onPointerDown(event, context);
    // Only the pointer that began the erase may change or release its draft.
    if (_disposed || _pointer != null) return;
    // A quick second stroke may arrive before the first hit test finishes.
    // Keep its release in the queue, so the two edits commit separately.
    if (data.mode != .stroke ||
        !_gesture.released ||
        _gesture.running == null) {
      resetInput(context.getDocumentBloc());
    }
    _pointer = event.pointer;
    _currentPos = event.localPosition;
    context.refreshForegrounds();
    await _erase(event.localPosition, context);
  }

  @override
  List<Renderer> createForegrounds(
    EditorController editorController,
    NoteData document,
    DocumentPage page,
    DocumentInfo info, [
    Area? currentArea,
  ]) => [
    if (_currentPos != null)
      EraserCursor(
        ToolCursorData(EraserInfo(_radius(editorController)), _currentPos!),
      ),
    if (data.mode == .stroke)
      ..._pendingChanges.values.expand(
        (elements) => elements.map((e) => Renderer.fromInstance(e)),
      ),
  ];

  double _radius(EditorController controller) =>
      data.strokeWidth / controller.transformCubit.toolScale();

  @override
  Map<String, RendererState> get rendererStates => switch (data.mode) {
    .stroke => Map.fromEntries(
      _pendingChanges.keys.map((e) => MapEntry(e, RendererState.hidden)),
    ),
    .path => Map.fromEntries(
      _erased.map((e) => MapEntry(e, RendererState.hidden)),
    ),
  };

  @override
  Future<void> onPointerMove(
    PointerMoveEvent event,
    EventContext context,
  ) async {
    if (_disposed || event.pointer != _pointer) return;
    _currentPos = event.localPosition;
    context.refreshForegrounds();
    await _erase(event.localPosition, context);
  }

  @override
  void onPointerHover(PointerHoverEvent event, EventContext context) {
    if (_disposed) return;
    _currentPos = event.localPosition;
    context.refreshForegrounds();
  }

  @override
  void onPointerCancel(PointerCancelEvent event, EventContext context) {
    if (_pointer != event.pointer) return;
    _cancelErase(context);
  }

  @override
  void onScaleStartAbort(ScaleStartDetails details, EventContext context) {
    if (_pointer != null) _cancelErase(context);
  }

  void _cancelErase(EventContext context) {
    resetInput(context.getDocumentBloc());
    context.refresh();
  }

  @override
  void onPageLeaving(DocumentBloc bloc, String? pageName) => resetInput(bloc);

  @override
  void onDocumentRestored(DocumentBloc bloc) => resetInput(bloc);

  @override
  void resetInput(DocumentBloc bloc) {
    _pointer = null;
    _gesture.cancel();
    _gesture = _EraserGesture();
    _currentPos = null;
    _submittedPathErase = false;
    _bloc = null;
    _pendingChanges.clear();
    _erased.clear();
  }

  Future<void> _erase(
    Offset position,
    EventContext context, {
    bool force = false,
  }) {
    if (_disposed) return Future.value();
    final gesture = _gesture;
    // A stroke must follow bends, even when a previous hit test is pending.
    gesture.released = force;
    if (data.mode == .path) gesture.queued.clear();
    gesture.queued.add((position: position, context: context, force: force));
    // All callers wait for the entire drain, including the latest queued move.
    // Schedule after assigning the future so even synchronous work is tracked.
    return gesture.running ??= Future<void>.microtask(() async {
      try {
        while (!gesture.cancelled && gesture.queued.isNotEmpty) {
          final next = gesture.queued.removeFirst();
          await _eraseAt(
            next.position,
            next.context,
            gesture,
            force: next.force,
          );
          if (next.force && data.mode == .stroke && !gesture.cancelled) {
            gesture.lastErased = null;
            if (_pendingChanges.isNotEmpty) {
              next.context.getDocumentBloc().add(
                ElementsChanged(
                  Map.from(_pendingChanges),
                  pageName: next.context.getState()?.pageName,
                ),
              );
              _pendingChanges.clear();
              // Let the bloc deliver the edit before another queued stroke.
              if (gesture.queued.isNotEmpty) {
                await Future<void>.delayed(Duration.zero);
              }
            }
          }
        }
      } finally {
        gesture.running = null;
        gesture.queued.clear();
      }
    });
  }

  Future<void> _eraseAt(
    Offset position,
    EventContext context,
    _EraserGesture gesture, {
    bool force = false,
  }) async {
    final cubit = context.getEditorController();
    final transform = cubit.transformCubit.state;
    final locks = cubit.viewCubit.state.locks;
    final globalPos = transform.localToGlobal(position);
    final size = _radius(cubit);
    final previous = gesture.lastErased;
    final from = data.mode == .stroke && data.hitElementMode != .full
        ? previous
        : null;
    // Ignore subpixel jitter without cutting corners on large erasers.
    final spacing = from != null ? min(size * 0.25, 1 / transform.size) : size;
    final threshold = force ? 0.0 : spacing;
    if (context.getPage() == null ||
        (previous != null &&
            (globalPos - previous).distanceSquared <= threshold * threshold)) {
      return;
    }
    final bloc = context.getDocumentBloc();
    Iterable<Renderer<PadElement>> ray;
    if (from == null) {
      ray = await bloc.rayCast(
        globalPos,
        size,
        useCollection: locks.lockCollection,
        useLayer: locks.lockLayer,
        hitElementMode: data.hitElementMode,
      );
    } else {
      // The broad phase must also enclose the screen-aligned square at the
      // pointer, which is the original hit area for non-pen elements.
      final delta = globalPos - from;
      final angle = delta.direction + transform.rotation;
      final padding = size * (cos(angle).abs() + sin(angle).abs());
      final candidates = await bloc.rayCastRect(
        Rect.fromCenter(
          center: from + delta / 2,
          width: delta.distance + 2 * padding,
          height: 2 * padding,
        ),
        rotation: delta.direction * 180 / pi,
        useCollection: locks.lockCollection,
        useLayer: locks.lockLayer,
        hitElementMode: data.hitElementMode,
      );
      final tip = Rect.fromCircle(
        center: globalPos,
        radius: size,
      ).toPolygon(rotation: -transform.rotation);
      ray = candidates.where(
        (r) =>
            r.element is PenElement ||
            r.getHitCalculator().hitPolygon(
              tip,
              hitElementMode: data.hitElementMode,
            ),
      );
    }
    // Resetting input or switching tools invalidates an in-flight ray cast.
    if (gesture.cancelled) return;
    if (!data.eraseElements) ray = ray.where((e) => e.element.isStroke());

    switch (data.mode) {
      case .stroke:
        _changeStrokeElements(ray, globalPos, size, context, from);
      case .path:
        await _erasePathElements(ray.map((e) => e.element), context);
    }
    if (!gesture.cancelled) gesture.lastErased = globalPos;
  }

  void _changeStrokeElements(
    Iterable<Renderer<PadElement>> renderers,
    Offset globalPos,
    double radius,
    EventContext context,
    Offset? from,
  ) {
    var anyChanged = false;

    for (final renderer in renderers) {
      final element = renderer.element;
      final id = element.id;
      if (id == null) continue;
      if (element is! PenElement) {
        if (!_pendingChanges.containsKey(id)) {
          _pendingChanges[id] = [];
          anyChanged = true;
        }
        continue;
      }

      final fragments = _pendingChanges[id] ?? [element];
      final replacements = <PenElement>[];
      var changed = false;
      for (final fragment in fragments) {
        final source = fragment.rotation == 0 && fragment.shear == 0
            ? null
            : identical(fragment, element)
            ? renderer
            : PenRenderer(fragment);
        final paths = cutPenPointsForEraser(
          fragment.points,
          globalPos,
          radius,
          from: from,
          transform: source?.transformPoint,
        );
        if (paths == null) {
          replacements.add(fragment);
          continue;
        }
        changed = true;
        final extra = fragment.fragmentExtra;
        for (final points in paths) {
          var piece = fragment.copyWith(
            points: points,
            id: createUniqueId(),
            extra: extra,
          );
          if (source != null) {
            // Each piece rotates and shears about its own paint bounds.
            // Move that pivot to where the original transform placed it.
            final pivot = PenRenderer(piece).rect.center;
            final shift = source.transformPoint(pivot) - pivot;
            piece = piece.copyWith(
              points: [
                for (final p in points)
                  PathPoint(p.x + shift.dx, p.y + shift.dy, p.pressure),
              ],
            );
          }
          replacements.add(piece);
        }
      }
      if (changed) {
        _pendingChanges[id] = replacements;
        anyChanged = true;
      }
    }

    if (anyChanged) context.refreshForegrounds();
  }

  Future<void> _erasePathElements(
    Iterable<PadElement> elements,
    EventContext context,
  ) async {
    var changed = false;
    for (final id in elements.map((e) => e.id).nonNulls) {
      if (_erased.add(id)) changed = true;
    }
    if (!changed) return;
    await context.refresh();
  }

  @override
  Future<void> onPointerUp(PointerUpEvent event, EventContext context) async {
    if (event.pointer != _pointer) return;
    _pointer = null;
    final gesture = _gesture;
    await _erase(event.localPosition, context, force: true);
    if (_disposed || gesture.cancelled) return;
    if (data.mode != .path || _erased.isEmpty) return;
    final bloc = _bloc = context.getDocumentBloc();
    bloc.add(
      ElementsRemoved(_erased.toList(), pageName: context.getState()?.pageName),
    );
    _submittedPathErase = true;
  }

  @override
  Future<void> onViewportUpdated(
    CameraViewport currentViewport,
    CameraViewport newViewport,
  ) async {
    if (!_submittedPathErase || _erased.isEmpty) return;
    final gesture = _gesture;
    final bloc = _bloc;
    _submittedPathErase = false;
    _erased.clear();
    await bloc?.refresh(allowBake: true);
    if (!gesture.cancelled) await bloc?.delayedBake();
  }

  @override
  void dispose(DocumentBloc bloc) {
    _disposed = true;
    resetInput(bloc);
    _bloc = null;
  }

  @override
  MouseCursor get cursor => SystemMouseCursors.none;
}
