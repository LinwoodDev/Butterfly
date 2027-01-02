part of '../renderer.dart';

Rect calculatePolygonRect(List<PolygonPoint> points) {
  if (points.isEmpty) return Rect.zero;
  Rect rect = .fromPoints(
    Offset(points.first.x, points.first.y),
    Offset(points.first.x, points.first.y),
  );
  for (final point in points) {
    final offset = Offset(point.x, point.y);
    rect = rect.expandToInclude(Rect.fromPoints(offset, offset));
    if (point.handleIn != null) {
      final handleInOffset = Offset(point.handleIn!.x, point.handleIn!.y);
      rect = rect.expandToInclude(
        Rect.fromPoints(handleInOffset, handleInOffset),
      );
    }
    if (point.handleOut != null) {
      final handleOutOffset = Offset(point.handleOut!.x, point.handleOut!.y);
      rect = rect.expandToInclude(
        Rect.fromPoints(handleOutOffset, handleOutOffset),
      );
    }
  }
  return rect;
}

class PolygonRenderer extends Renderer<PolygonElement> {
  late final _geometry = _computePath();
  PolygonHitCalculator? _cachedHitCalculator;
  final _strokePaint = ElementPaintRenderer();
  final _fillPaint = ElementPaintRenderer();

  PolygonRenderer(super.element, [super.layer]);

  double get _strokeRadius => element.property.paint.previewColor.a > 0
      ? max(0, element.property.strokeWidth / 2)
      : 0;

  @override
  Rect get rect => _geometry.$2;

  @override
  Rect get expandedRect =>
      Renderer._expandedAabbFor(rect, rotation * pi / 180, shear);

  (Path, Rect) _computePath() {
    final points = element.points;
    if (points.isEmpty) return (Path(), Rect.zero);
    final first = points.first;
    final path = Path()..moveTo(0, 0);
    for (var i = 1; i < points.length; i++) {
      final point = points[i];
      final prev = points[i - 1];

      if (prev.handleOut != null || point.handleIn != null) {
        path.cubicTo(
          (prev.handleOut?.x ?? prev.x) - first.x,
          (prev.handleOut?.y ?? prev.y) - first.y,
          (point.handleIn?.x ?? point.x) - first.x,
          (point.handleIn?.y ?? point.y) - first.y,
          point.x - first.x,
          point.y - first.y,
        );
      } else {
        path.lineTo(point.x - first.x, point.y - first.y);
      }
    }

    if (points.length > 2) {
      final last = points.last;
      if ((first.toPoint().toOffset() - last.toPoint().toOffset()).distance <
          1.0) {
        path.close();
      }
    }
    final origin = first.toPoint().toOffset();
    return (
      path.shift(origin),
      path.getBounds().inflate(_strokeRadius).shift(origin),
    );
  }

  @override
  Future<void> setup(
    TransformCubit transformCubit,
    NoteData document,
    AssetService assetService,
    DocumentPage page,
  ) async {
    await Future.wait([
      _strokePaint.setup(element.property.paint, document, assetService),
      _fillPaint.setup(element.property.fillPaint, document, assetService),
    ]);
    await super.setup(transformCubit, document, assetService, page);
  }

  @override
  void dispose() {
    _strokePaint.dispose();
    _fillPaint.dispose();
    super.dispose();
  }

  @override
  bool onAssetUpdate(
    NoteData document,
    AssetService assetService,
    DocumentPage page,
    String path,
  ) => _strokePaint.uses(path) || _fillPaint.uses(path);

  @override
  void build(
    ui.Canvas canvas,
    ui.Size size,
    NoteData document,
    DocumentPage page,
    DocumentInfo info,
    CameraTransform transform, [
    ColorScheme? colorScheme,
    bool foreground = false,
  ]) {
    if (element.points.isEmpty) return;

    final (path, bounds) = _geometry;
    final property = element.property;

    if (property.fillPaint.previewColor.a > 0) {
      final fillPaint = _fillPaint.build(
        property.fillPaint,
        bounds,
        style: .fill,
      );
      canvas.drawPath(path, fillPaint);
    }
    if (property.paint.previewColor.a > 0) {
      final paint = _strokePaint.build(property.paint, bounds, style: .stroke)
        ..strokeWidth = property.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, paint);
    }
  }

  @override
  void buildSvg(
    XmlDocument xml,
    NoteData document,
    DocumentPage page,
    Rect viewportRect,
    SvgRenderContext export,
  ) {
    if (element.points.isEmpty || !rect.overlaps(viewportRect)) return;
    final svg = xml.getElement('svg');
    if (svg == null) return;

    final points = element.points;
    final first = points.first;
    final path = StringBuffer('M ${first.x} ${first.y}');
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final point = points[i];
      if (previous.handleOut != null || point.handleIn != null) {
        path.write(
          ' C ${previous.handleOut?.x ?? previous.x} '
          '${previous.handleOut?.y ?? previous.y} '
          '${point.handleIn?.x ?? point.x} '
          '${point.handleIn?.y ?? point.y} ${point.x} ${point.y}',
        );
      } else {
        path.write(' L ${point.x} ${point.y}');
      }
    }
    if (points.length > 2 &&
        (first.toPoint().toOffset() - points.last.toPoint().toOffset())
                .distance <
            1) {
      path.write(' Z');
    }

    final property = element.property;
    svg.createElement(
      'path',
      attributes: {
        'd': path.toString(),
        ..._fillPaint._svgAttributes(
          svg,
          'fill',
          property.fillPaint,
          rect,
          document,
        ),
        ..._strokePaint._svgAttributes(
          svg,
          'stroke',
          property.paint,
          rect,
          document,
        ),
        'stroke-width': '${property.strokeWidth}',
        'stroke-linecap': 'round',
        'stroke-linejoin': 'round',
      },
    );
  }

  @override
  ContextMenuItem? getContextMenuItem(DocumentBloc bloc, BuildContext context) {
    return ContextMenuItem(
      onPressed: () async {
        final pageName = bloc.state.pageName;
        if (pageName == null) return;
        bloc.editorController.toolCubit
            .fetchHandler<SelectHandler>(
              editable:
                  bloc.editorController.saveCubit.state.embedding?.editable !=
                  false,
            )
            ?.clearSelection(bloc);
        final polygon =
            await bloc.editorController.toolCubit.changeTemporaryHandler(
              context,
              bloc.editorController,
              PolygonTool(property: element.property),
              bloc: bloc,
            ) as PolygonHandler;
        if (bloc.state.pageName != pageName) return;
        polygon.editElement(element, pageName);
        await bloc.refreshForegrounds();
        await bloc.refreshToolbar();
        Navigator.of(context).pop();
      },
      icon: const PhosphorIcon(PhosphorIconsLight.polygon),
      label: AppLocalizations.of(context).edit,
    );
  }

  List<PolygonPoint> movePoints(Offset position, double scaleX, double scaleY) {
    final topLeft = rect.topLeft;
    final points = element.points.map((element) {
      final old = element.toPoint() - topLeft.toPoint();
      final x = old.x * scaleX + position.dx;
      final y = old.y * scaleY + position.dy;
      SimplePoint? handleIn, handleOut;
      final elementHandleIn = element.handleIn;
      final elementHandleOut = element.handleOut;
      if (elementHandleIn != null) {
        final oldHandleIn = elementHandleIn.toPoint() - topLeft.toPoint();
        handleIn = SimplePoint(
          oldHandleIn.x * scaleX + position.dx,
          oldHandleIn.y * scaleY + position.dy,
        );
      }
      if (elementHandleOut != null) {
        final oldHandleOut = elementHandleOut.toPoint() - topLeft.toPoint();
        handleOut = SimplePoint(
          oldHandleOut.x * scaleX + position.dx,
          oldHandleOut.y * scaleY + position.dy,
        );
      }
      return element.copyWith(
        x: x,
        y: y,
        handleIn: handleIn,
        handleOut: handleOut,
      );
    }).toList();
    return points;
  }

  @override
  PolygonHitCalculator createHitCalculator() {
    _cachedHitCalculator ??= PolygonHitCalculator(
      rect,
      element.points,
      0,
      element.property,
    );
    return _cachedHitCalculator!;
  }

  @override
  PolygonRenderer _transform({
    required Offset position,
    required double rotation,
    required double shear,
    double scaleX = 1,
    double scaleY = 1,
    double strokeWidthFactor = 1,
  }) => PolygonRenderer(
    element.copyWith(
      rotation: rotation,
      shear: shear,
      points: movePoints(position, scaleX, scaleY),
      property: element.property.copyWith(
        strokeWidth: element.property.strokeWidth * strokeWidthFactor,
      ),
    ),
    layer,
  );
}

class PolygonHitCalculator extends HitCalculator {
  final Rect elementRect;
  final double rotation;
  final PolygonProperty property;
  final List<Offset> _points;
  final Rect _bounds;

  PolygonHitCalculator(
    this.elementRect,
    List<PolygonPoint> points,
    this.rotation,
    this.property,
  ) : _points = _rotatePoints(
        _collectPoints(points),
        elementRect.center,
        rotation,
      ),
      _bounds = Renderer._expandedAabbFor(
        elementRect.inflate(
          property.paint.previewColor.a > 0 && property.strokeWidth > 0
              ? property.strokeWidth / 2
              : 0,
        ),
        rotation,
      );

  static List<Offset> _collectPoints(List<PolygonPoint> points) {
    if (points.isEmpty) return const [];

    final collected = <Offset>[];
    collected.add(Offset(points.first.x, points.first.y));

    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];

      if (prev.handleOut != null || curr.handleIn != null) {
        final previous = Offset(prev.x, prev.y);
        final handleOut = Offset(
          prev.handleOut?.x ?? prev.x,
          prev.handleOut?.y ?? prev.y,
        );
        final handleIn = Offset(
          curr.handleIn?.x ?? curr.x,
          curr.handleIn?.y ?? curr.y,
        );
        final current = Offset(curr.x, curr.y);

        const int steps = 10;
        for (int step = 1; step <= steps; step++) {
          final double t = step / steps;
          final double mt = 1 - t;

          final double x =
              (mt * mt * mt * previous.dx) +
              (3 * mt * mt * t * handleOut.dx) +
              (3 * mt * t * t * handleIn.dx) +
              (t * t * t * current.dx);

          final double y =
              (mt * mt * mt * previous.dy) +
              (3 * mt * mt * t * handleOut.dy) +
              (3 * mt * t * t * handleIn.dy) +
              (t * t * t * current.dy);

          collected.add(Offset(x, y));
        }
      } else {
        collected.add(Offset(curr.x, curr.y));
      }
    }
    if (collected.length > 1 && collected.first == collected.last) {
      collected.removeLast();
    }
    return collected;
  }

  static List<Offset> _rotatePoints(
    List<Offset> points,
    Offset center,
    double rotation,
  ) {
    if (points.isEmpty || rotation == 0) return points;
    final cosRotation = cos(rotation);
    final sinRotation = sin(rotation);
    return points
        .map((point) {
          final dx = point.dx - center.dx;
          final dy = point.dy - center.dy;
          return Offset(
            center.dx + dx * cosRotation - dy * sinRotation,
            center.dy + dx * sinRotation + dy * cosRotation,
          );
        })
        .toList(growable: false);
  }

  Rect _selectionBounds(List<Offset> polygon) {
    if (polygon.isEmpty) return Rect.zero;
    var minX = polygon.first.dx;
    var maxX = polygon.first.dx;
    var minY = polygon.first.dy;
    var maxY = polygon.first.dy;
    for (var index = 1; index < polygon.length; index++) {
      final point = polygon[index];
      if (point.dx < minX) minX = point.dx;
      if (point.dx > maxX) maxX = point.dx;
      if (point.dy < minY) minY = point.dy;
      if (point.dy > maxY) maxY = point.dy;
    }
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  @override
  bool hitPolygon(
    List<Offset> polygon, {
    HitElementMode hitElementMode = .touchAnywhere,
  }) {
    if (hitElementMode == .none) return false;
    if (polygon.isEmpty || _points.isEmpty) return false;
    if (!_bounds
        .inflate(1e-7)
        .overlaps(_selectionBounds(polygon).inflate(1e-7))) {
      return false;
    }

    return hitShape(polygon, _points, hitElementMode);
  }
}
