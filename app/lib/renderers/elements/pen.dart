part of '../renderer.dart';

extension PenPressure on PenElement {
  static const _pressureKey = 'simulatePressure';

  bool get simulatePressure {
    final explicit = extra[_pressureKey];
    if (explicit is bool) return explicit;
    if (points.length < 2) return true;
    final pressure = points[1].pressure;
    for (var i = 2; i < points.length; i++) {
      if (points[i].pressure != pressure) return false;
    }
    return true;
  }

  // A cut can leave only constant-pressure samples from a pressure-sensitive
  // stroke. Keep the original mode across subsequent edits and saves.
  Map<String, dynamic> get fragmentExtra => extra[_pressureKey] is bool
      ? extra
      : {...extra, _pressureKey: simulatePressure};
}

class PenRenderer extends CombinableRenderer<PenElement> {
  PenRenderer(super.element, [super.layer]);

  late final Rect _pointRect = _calculateRect(element.points);

  @override
  Offset paintOrigin(CameraTransform transform) => _pointRect.center;

  @override
  Rect get rect => _paintBounds ?? _computePaths();

  @override
  Rect get expandedRect =>
      Renderer._expandedAabbFor(rect, rotation * pi / 180, shear);

  @override
  String? get combineId => element.combineId;

  @override
  bool get needsOwnLayer =>
      element.property.paint.previewColor.a > 0 &&
      element.property.fillPaint.previewColor.a > 0;

  bool get _hasBlur =>
      element.property.paint.blur > 0 || element.property.fillPaint.blur > 0;

  @override
  Rect? get layerBounds => _hasBlur ? null : expandedRect;

  // Nested drawings can contain thousands of paths within a single pixel.
  @override
  bool shouldPaint(CameraTransform transform) =>
      rect.longestSide * transform.size * transform.pixelRatio >= 0.1 ||
      _hasBlur;

  Path? _cachedFillPath;
  Path? _cachedStrokePath;
  Rect? _paintBounds;
  PathHitCalculator? _cachedHitCalculator;
  final _strokePaint = ElementPaintRenderer();
  final _fillPaint = ElementPaintRenderer();

  void _ensurePaths() {
    if (_cachedFillPath == null && _cachedStrokePath == null) {
      _computePaths();
    }
  }

  static Rect _calculateRect(List<PathPoint> points) {
    if (points.isEmpty) return Rect.zero;
    var left = points.first.x;
    var top = points.first.y;
    var right = left;
    var bottom = top;
    for (final point in points.skip(1)) {
      left = min(left, point.x);
      top = min(top, point.y);
      right = max(right, point.x);
      bottom = max(bottom, point.y);
    }
    return Rect.fromLTRB(left, top, right, bottom);
  }

  void _clearCachedPaths() {
    _cachedFillPath = null;
    _cachedStrokePath = null;
    _cachedHitCalculator = null;
  }

  Rect _computePaths() {
    final points = element.points;
    if (points.isEmpty) return Rect.zero;
    final property = element.property;
    final origin = _pointRect.center;
    Path? fillPath, strokePath;

    if (property.fillPaint.previewColor.a > 0) {
      fillPath = Path();
      final first = points.first.toOffset() - origin;
      fillPath.moveTo(first.dx, first.dy);
      for (var i = 1; i < points.length; i++) {
        final point = points[i].toOffset() - origin;
        fillPath.lineTo(point.dx, point.dy);
      }
    }

    if (property.paint.previewColor.a > 0) {
      final outlinePoints = _getOutlinePoints();
      if (outlinePoints.isNotEmpty) {
        strokePath = Path();
        if (outlinePoints.length < 2) {
          strokePath.addOval(
            Rect.fromCircle(center: outlinePoints[0], radius: 1),
          );
        } else {
          strokePath.moveTo(outlinePoints[0].dx, outlinePoints[0].dy);
          for (final (control, end) in _outlineCurves(outlinePoints)) {
            strokePath.quadraticBezierTo(
              control.dx,
              control.dy,
              end.dx,
              end.dy,
            );
          }
        }
      }
    }
    // Flutter paths store coordinates at single precision. Measure near the
    // origin so moving a stroke does not change its bounds relative to its points.
    final fill = fillPath?.getBounds();
    final stroke = strokePath?.getBounds();
    final bounds = fill == null
        ? stroke
        : stroke?.expandToInclude(fill) ?? fill;
    _cachedFillPath = fillPath;
    _cachedStrokePath = strokePath;
    return _paintBounds = bounds?.shift(origin) ?? _pointRect;
  }

  @override
  Future<void> setup(
    TransformCubit transformCubit,
    NoteData document,
    AssetService assetService,
    DocumentPage page,
  ) async {
    final points = element.points;
    if (points.isEmpty) return;
    final property = element.property;
    await Future.wait([
      _strokePaint.setup(property.paint, document, assetService),
      _fillPaint.setup(property.fillPaint, document, assetService),
    ]);
    await super.setup(transformCubit, document, assetService, page);
  }

  @override
  void dispose() {
    _strokePaint.dispose();
    _fillPaint.dispose();
    _clearCachedPaths();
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
  void onHidden(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    ui.Size size,
  ) {
    _clearCachedPaths();
  }

  @override
  void build(
    Canvas canvas,
    Size size,
    NoteData document,
    DocumentPage page,
    DocumentInfo info,
    CameraTransform transform, [
    ColorScheme? colorScheme,
    bool foreground = false,
  ]) {
    _build(canvas);
  }

  @override
  void buildCombined(Canvas canvas) {
    _build(canvas, combined: true);
  }

  /// Draw just the ink geometry without textures, color or blur.
  void paintSilhouette(Canvas canvas, Paint paint) {
    _ensurePaths();
    if (_cachedFillPath case final path?) canvas.drawPath(path, paint);
    if (_cachedStrokePath case final path?) canvas.drawPath(path, paint);
  }

  void _build(Canvas canvas, {bool combined = false}) {
    final points = element.points;
    if (points.isEmpty) return;
    final property = element.property;

    _ensurePaths();

    if (property.fillPaint.previewColor.a > 0 && _cachedFillPath != null) {
      final paint = _fillPaint.build(
        property.fillPaint,
        rect,
        origin: _pointRect.center,
        style: .fill,
      )..strokeCap = StrokeCap.round;
      _drawPath(canvas, _cachedFillPath!, paint, combined: combined);
    }
    if (property.paint.previewColor.a > 0 && _cachedStrokePath != null) {
      final paint = _strokePaint.build(
        property.paint,
        rect,
        origin: _pointRect.center,
        style: .fill,
      )..strokeCap = StrokeCap.round;
      _drawPath(canvas, _cachedStrokePath!, paint, combined: combined);
    }
  }

  void _drawPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required bool combined,
  }) {
    if (combined) {
      final blur = paint.maskFilter;
      if (blur == null) {
        paint.blendMode = BlendMode.src;
      } else {
        // Impeller draws the blurred mask as a rectangle, so src would also
        // replace pixels with zero coverage. Remove the destination by the
        // mask's coverage, then add the blurred source at its original opacity.
        canvas.drawPath(
          path,
          Paint()
            ..maskFilter = blur
            ..blendMode = BlendMode.dstOut,
        );
        paint.blendMode = BlendMode.plus;
      }
    }
    canvas.drawPath(path, paint);
  }

  List<Offset> _getOutlinePoints() {
    final currentZoom = element.zoom ?? kMaxZoom;
    final property = element.property;
    final center = _pointRect.center;
    var outlinePoints = freehand.getStroke(
      [
        for (final point in element.points)
          PathPoint.fromPoint(
            ((point.toOffset() - center) * currentZoom).toPoint(),
            point.pressure,
          ).toFreehandPoint(),
      ],
      options: freehand.StrokeOptions(
        size: property.strokeWidth * currentZoom,
        thinning: property.thinning.clamp(0, 1),
        smoothing: property.smoothing.clamp(0, 1),
        streamline: property.streamline.clamp(.1, 1),
        simulatePressure: element.simulatePressure,
      ),
    );

    return [for (final point in outlinePoints) point / currentZoom];
  }

  Iterable<(Offset, Offset)> _outlineCurves(List<Offset> points) sync* {
    for (var i = 1; i < points.length - 1; i++) {
      yield (points[i], Offset.lerp(points[i], points[i + 1], 0.5)!);
    }
  }

  @override
  void buildSvg(
    XmlDocument xml,
    NoteData document,
    DocumentPage page,
    Rect viewportRect, {
    double zoom = 1,
  }) {
    final points = element.points;
    final property = element.property;
    if (points.isEmpty) return;
    final svg = xml.getElement('svg');
    if (svg == null) return;

    if (property.fillPaint.previewColor.a > 0) {
      final first = points.first;
      final path = StringBuffer('M ${first.x} ${first.y}');
      for (var i = 1; i < points.length; i++) {
        final point = points[i];
        path.write(' L ${point.x} ${point.y}');
      }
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
          'stroke': 'none',
          'stroke-linecap': 'round',
          'stroke-linejoin': 'round',
        },
      );
    }
    if (property.paint.previewColor.a > 0) {
      final center = _pointRect.center;
      final outlinePoints = _getOutlinePoints();
      if (outlinePoints.isEmpty) return;
      final attributes = _strokePaint._svgAttributes(
        svg,
        'fill',
        property.paint,
        rect,
        document,
      );
      final first = outlinePoints.first + center;
      if (outlinePoints.length == 1) {
        svg.createElement(
          'circle',
          attributes: {
            'cx': '${first.dx}',
            'cy': '${first.dy}',
            'r': '1',
            ...attributes,
          },
        );
        return;
      }

      final path = StringBuffer('M ${first.dx} ${first.dy}');
      for (final (control, end) in _outlineCurves(outlinePoints)) {
        final c = control + center;
        final p = end + center;
        path.write(' Q ${c.dx} ${c.dy} ${p.dx} ${p.dy}');
      }
      path.write(' Z');

      svg.createElement(
        'path',
        attributes: {
          'd': path.toString(),
          ...attributes,
          'stroke': 'none',
          'stroke-linecap': 'round',
          'stroke-linejoin': 'round',
        },
      );
    }
  }

  List<PathPoint> movePoints(Offset position, double scaleX, double scaleY) {
    final origin = rect.topLeft;
    return [
      for (final point in element.points)
        point.copyWith(
          x: (point.x - origin.dx) * scaleX + position.dx,
          y: (point.y - origin.dy) * scaleY + position.dy,
        ),
    ];
  }

  @override
  PenRenderer _transform({
    required Offset position,
    required double rotation,
    required double shear,
    double scaleX = 1,
    double scaleY = 1,
    double strokeWidthFactor = 1,
  }) => PenRenderer(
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

  @override
  PathHitCalculator createHitCalculator() {
    _cachedHitCalculator ??= PathHitCalculator(rect, element.points, 0);
    return _cachedHitCalculator!;
  }
}

class PathHitCalculator extends HitCalculator {
  final Rect elementRect;
  final List<PathPoint> points;
  final double rotation;
  final double _cos;
  final double _sin;

  PathHitCalculator(this.elementRect, this.points, this.rotation)
    : _cos = rotation == 0 ? 1 : cos(rotation),
      _sin = rotation == 0 ? 0 : sin(rotation);

  Offset _rotatePoint(PathPoint point) {
    if (rotation == 0) return point.toOffset();
    final center = elementRect.center;
    final dx = point.x - center.dx;
    final dy = point.y - center.dy;
    return Offset(
      center.dx + dx * _cos - dy * _sin,
      center.dy + dx * _sin + dy * _cos,
    );
  }

  @override
  bool hitPolygon(
    List<ui.Offset> polygon, {
    HitElementMode hitElementMode = .touchAnywhere,
  }) {
    if (points.isEmpty || polygon.isEmpty || hitElementMode == .none) {
      return false;
    }
    final path = points.map(_rotatePoint).toList();
    if (hitElementMode == .full) {
      return path.every((point) => isPointInPolygon(polygon, point));
    }
    if (path.length == 1) return isPointInPolygon(polygon, path.first);
    // A pen path is open: test each segment without closing the last point
    // back to the first, and include crossings between sparse samples.
    for (var i = 1; i < path.length; i++) {
      if (isPolygonInPolygon(polygon, [path[i - 1], path[i]])) return true;
    }
    return false;
  }
}
