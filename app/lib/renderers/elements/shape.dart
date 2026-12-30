part of '../renderer.dart';

({Offset tip, Offset left, Offset right}) _trianglePoints(
  Rect rect,
  ShapeElement element,
) {
  final flippedVertically = element.secondPosition.y < element.firstPosition.y;
  return flippedVertically
      ? (tip: rect.bottomCenter, left: rect.topLeft, right: rect.topRight)
      : (tip: rect.topCenter, left: rect.bottomLeft, right: rect.bottomRight);
}

class ShapeRenderer extends Renderer<ShapeElement> {
  final _strokePaint = ElementPaintRenderer();
  final _fillPaint = ElementPaintRenderer();

  @override
  Rect get rect {
    final bounds = Rect.fromPoints(
      element.firstPosition.toOffset(),
      element.secondPosition.toOffset(),
    );
    final property = element.property;
    if (property.shape is LineShape) {
      return bounds.inflate(max(0, property.strokeWidth / 2));
    }
    return bounds;
  }

  ShapeRenderer(super.element, [super.layer]);

  @override
  Offset paintOrigin(CameraTransform transform) =>
      element.property.shape is LineShape &&
          element.property.strokeStyle == .dotted
      ? transform.position
      : rect.center;

  ElementPaint get _shapeFillPaint => switch (element.property.shape) {
    CircleShape(:final fillPaint) => fillPaint,
    RectangleShape(:final fillPaint) => fillPaint,
    TriangleShape(:final fillPaint) => fillPaint,
    _ => const ElementPaint.solid(color: .transparent),
  };

  @override
  Future<void> setup(
    TransformCubit transformCubit,
    NoteData document,
    AssetService assetService,
    DocumentPage page,
  ) async {
    await Future.wait([
      _strokePaint.setup(element.property.paint, document, assetService),
      _fillPaint.setup(_shapeFillPaint, document, assetService),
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
  Rect get expandedRect {
    final rect = this.rect;
    final expanded = rect.isEmpty
        ? rect.inflate(max(element.property.strokeWidth / 2, 1))
        : rect;
    return Renderer._expandedAabbFor(expanded, rotation * pi / 180, shear);
  }

  (double, double) get _dashPattern {
    final property = element.property;
    final dash = property.strokeWidth * property.dashMultiplier;
    return (dash, dash + property.strokeWidth * 2 * property.gapMultiplier);
  }

  // Clip long dotted lines before converting coordinates to a Flutter path.
  // Project the viewport onto the line and start on a full pattern boundary.
  Path _linePath(Offset origin, Rect? viewport) {
    var start = element.firstPosition.toOffset() - origin;
    var end = element.secondPosition.toOffset() - origin;
    if (viewport != null) {
      final (_, period) = _dashPattern;
      final delta = end - start;
      final length = delta.distance;
      if (period > 0 && length > period && length.isFinite) {
        final unit = delta / length;
        final center = viewport.center - start;
        final along = center.dx * unit.dx + center.dy * unit.dy;
        final radius =
            (viewport.width * unit.dx.abs() + viewport.height * unit.dy.abs()) /
            2;
        final first = max(0.0, along - radius);
        final last = min(length, along + radius);
        if (first >= last) return Path();
        if (last < length) end = start + unit * last;
        start += unit * (first - first % period);
      }
    }
    return Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
  }

  // Split on complete pattern boundaries, so clipping never shifts the dashes.
  // A contour can be billions of pixels long while only a few dashes are visible.
  Path _visibleDashes(Path source, Rect viewport, double dash, double period) {
    final result = Path();
    for (final metric in source.computeMetrics()) {
      // Only count locally. A global dash index can exceed the range of
      // consecutive integers on the web when zoomed into a very large shape.
      void append(double first, double count) {
        if (count > 1 && count * period > viewport.longestSide) {
          final start = first * period;
          final stop = min((first + count) * period, metric.length);
          if (start >= stop) return;
          final bounds = metric.extractPath(start, stop).getBounds();
          if (!viewport.overlaps(bounds)) return;
          final half = (count / 2).floorToDouble();
          append(first, half);
          append(first + half, count - half);
          return;
        }
        for (var i = 0; i < count; i++) {
          final distance = (first + i) * period;
          final segment = metric.extractPath(distance, distance + dash);
          if (viewport.overlaps(segment.getBounds())) {
            result.addPath(segment, Offset.zero);
          }
        }
      }

      final count = (metric.length / period).ceilToDouble();
      if (count.isFinite) append(0, count);
    }
    return result;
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
    final property = element.property;
    final shape = property.shape;
    final strokeWidth = property.strokeWidth;
    final dotted = property.strokeStyle == .dotted;
    if (dotted && shape is LineShape && strokeWidth <= 0) return;
    final origin = paintOrigin(transform);
    final viewport = dotted
        ? localViewport(transform.localToGlobalRect(Offset.zero & size))
              .shift(-origin)
              .inflate(strokeWidth / 2 + 3 * property.paint.blur)
        : null;

    void stroke(Path path) {
      final paint = _buildPaint(origin: origin);
      if (viewport == null) {
        canvas.drawPath(path, paint);
        return;
      }
      final (dash, period) = _dashPattern;
      if (dash <= 0 || period <= 0 || !period.isFinite || !viewport.isFinite) {
        return;
      }
      final pixelScale =
          transform.size * transform.pixelRatio * (1 + shear.abs());
      if (period * pixelScale < 1 || period < property.paint.blur) {
        // Average the area covered by a dash and its two round caps
        // when the individual repeats cannot be resolved.
        final coverage = min(1.0, (dash + pi * strokeWidth / 4) / period);
        paint.color = paint.color.withValues(alpha: paint.color.a * coverage);
      } else if (period > dash) {
        path = _visibleDashes(path, viewport, dash, period);
      }
      canvas.drawPath(path, paint);
    }

    final drawRect = rect.shift(-origin).inflate(-strokeWidth / 2);
    if (shape is RectangleShape) {
      // Percentage-based radius
      final topLeftCornerRadius = Radius.circular(
        shape.topLeftCornerRadius / 100 * drawRect.shortestSide,
      );
      final topRightCornerRadius = Radius.circular(
        shape.topRightCornerRadius / 100 * drawRect.shortestSide,
      );
      final bottomLeftCornerRadius = Radius.circular(
        shape.bottomLeftCornerRadius / 100 * drawRect.shortestSide,
      );
      final bottomRightCornerRadius = Radius.circular(
        shape.bottomRightCornerRadius / 100 * drawRect.shortestSide,
      );
      final rrect = RRect.fromRectAndCorners(
        drawRect,
        topLeft: topLeftCornerRadius,
        topRight: topRightCornerRadius,
        bottomLeft: bottomLeftCornerRadius,
        bottomRight: bottomRightCornerRadius,
      );
      canvas.drawRRect(
        rrect,
        _buildPaint(paint: shape.fillPaint, style: .fill),
      );
      if (strokeWidth > 0) stroke(Path()..addRRect(rrect));
    } else if (shape is CircleShape) {
      canvas.drawOval(
        drawRect,
        _buildPaint(paint: shape.fillPaint, style: .fill),
      );
      if (strokeWidth > 0) stroke(Path()..addOval(drawRect));
    } else if (shape is LineShape) {
      stroke(_linePath(origin, viewport));
    } else if (shape is TriangleShape) {
      final points = _trianglePoints(drawRect, element);
      final path = Path()
        ..moveTo(points.tip.dx, points.tip.dy)
        ..lineTo(points.right.dx, points.right.dy)
        ..lineTo(points.left.dx, points.left.dy)
        ..close();
      canvas.drawPath(path, _buildPaint(paint: shape.fillPaint, style: .fill));
      if (strokeWidth > 0) {
        stroke(path);
      }
    }
  }

  Paint _buildPaint({
    ElementPaint? paint,
    PaintingStyle? style,
    Offset? origin,
  }) {
    final renderer = paint == null ? _strokePaint : _fillPaint;
    final effectiveStyle = style ?? PaintingStyle.stroke;
    final bounds = effectiveStyle == .stroke ? expandedRect : rect;
    final result = renderer.build(
      paint ?? element.property.paint,
      bounds,
      origin: origin ?? rect.center,
      style: effectiveStyle,
    );
    return result
      ..strokeWidth = element.property.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
  }

  /// Returns SVG stroke-dasharray attribute value based on stroke style
  String? _getSvgDashArray() {
    final property = element.property;
    final strokeWidth = property.strokeWidth;
    final dashMultiplier = property.dashMultiplier;
    final gapMultiplier = property.gapMultiplier;
    return switch (property.strokeStyle) {
      .solid => null,
      .dotted =>
        '${strokeWidth * dashMultiplier},${strokeWidth * 2 * gapMultiplier}',
    };
  }

  @override
  void buildSvg(
    XmlDocument xml,
    NoteData document,
    DocumentPage page,
    Rect viewportRect,
    SvgRenderContext export,
  ) {
    if (!rect.overlaps(viewportRect)) return;
    final svg = xml.getElement('svg');
    if (svg == null) return;

    final shape = element.property.shape;
    final strokeWidth = element.property.strokeWidth;
    final drawRect = rect.inflate(-strokeWidth / 2);
    final paintAttributes = {
      if (shape is LineShape)
        'fill': 'none'
      else
        ..._fillPaint._svgAttributes(
          svg,
          'fill',
          _shapeFillPaint,
          rect,
          document,
        ),
      ..._strokePaint._svgAttributes(
        svg,
        'stroke',
        element.property.paint,
        expandedRect,
        document,
      ),
      'stroke-width': '${strokeWidth}px',
      'stroke-linecap': 'round',
      'stroke-linejoin': 'round',
      'stroke-dasharray': ?_getSvgDashArray(),
    };

    if (shape is RectangleShape) {
      final topLeftRadius =
          shape.topLeftCornerRadius / 100 * drawRect.shortestSide;
      final topRightRadius =
          shape.topRightCornerRadius / 100 * drawRect.shortestSide;
      final bottomLeftRadius =
          shape.bottomLeftCornerRadius / 100 * drawRect.shortestSide;
      final bottomRightRadius =
          shape.bottomRightCornerRadius / 100 * drawRect.shortestSide;
      // Build d path with radius
      var d = 'M${drawRect.left + topLeftRadius} ${drawRect.top} ';
      // Top right corner
      d += 'L${drawRect.right - topRightRadius} ${drawRect.top} ';
      d += 'A$topRightRadius $topRightRadius 0 0 1 ';
      d += '${drawRect.right} ${drawRect.top + topRightRadius} ';
      // Bottom right corner
      d += 'L${drawRect.right} ${drawRect.bottom - bottomRightRadius} ';
      d += 'A$bottomRightRadius $bottomRightRadius 0 0 1 ';
      d += '${drawRect.right - bottomRightRadius} ${drawRect.bottom} ';
      // Bottom left corner
      d += 'L${drawRect.left + bottomLeftRadius} ${drawRect.bottom} ';
      d += 'A$bottomLeftRadius $bottomLeftRadius 0 0 1 ';
      d += '${drawRect.left} ${drawRect.bottom - bottomLeftRadius} ';
      // Top left corner
      d += 'L${drawRect.left} ${drawRect.top + topLeftRadius} ';
      d += 'A$topLeftRadius $topLeftRadius 0 0 1 ';
      d += '${drawRect.left + topLeftRadius} ${drawRect.top} ';
      d += 'Z';
      svg.createElement('path', attributes: {'d': d, ...paintAttributes});
    } else if (shape is CircleShape) {
      svg.createElement(
        'ellipse',
        attributes: {
          'cx': '${drawRect.center.dx}',
          'cy': '${drawRect.center.dy}',
          'rx': '${(drawRect.width / 2).abs()}',
          'ry': '${(drawRect.height / 2).abs()}',
          ...paintAttributes,
        },
      );
    } else if (shape is LineShape) {
      svg.createElement(
        'line',
        attributes: {
          'x1': '${element.firstPosition.x}px',
          'y1': '${element.firstPosition.y}px',
          'x2': '${element.secondPosition.x}px',
          'y2': '${element.secondPosition.y}px',
          ...paintAttributes,
        },
      );
    } else if (shape is TriangleShape) {
      final points = _trianglePoints(drawRect, element);
      final d =
          'M${points.tip.dx} ${points.tip.dy} '
          'L${points.right.dx} ${points.right.dy} '
          'L${points.left.dx} ${points.left.dy} Z';
      svg.createElement('path', attributes: {'d': d, ...paintAttributes});
    }
  }

  @override
  ShapeRenderer _transform({
    required Offset position,
    required double rotation,
    required double shear,
    double scaleX = 1,
    double scaleY = 1,
    double strokeWidthFactor = 1,
  }) {
    final rect = this.rect;
    final previous = rect.topLeft;
    final localFirst = element.firstPosition.toOffset() - previous;
    final localSecond = element.secondPosition.toOffset() - previous;

    return ShapeRenderer(
      element.copyWith(
        shear: shear,
        firstPosition: (localFirst.scale(scaleX, scaleY) + position).toPoint(),
        secondPosition: (localSecond.scale(scaleX, scaleY) + position)
            .toPoint(),
        rotation: rotation,
        property: element.property.copyWith(
          strokeWidth: element.property.strokeWidth * strokeWidthFactor,
        ),
      ),
      layer,
    );
  }

  @override
  HitCalculator createHitCalculator() {
    return ShapeHitCalculator(element, rect, 0);
  }
}

class ShapeHitCalculator extends HitCalculator {
  final ShapeElement element;
  final Rect rect;
  final double rotation;

  ShapeHitCalculator(this.element, this.rect, this.rotation);

  bool get _isPointShape => rect.width == 0 && rect.height == 0;

  bool _hitEllipse(List<Offset> polygon, HitElementMode mode) {
    if (polygon.isEmpty || !isFinitePolygon(polygon)) return false;
    final rx = rect.width / 2, ry = rect.height / 2;
    if (rx == 0 || ry == 0) {
      final ends = [
        rect.topLeft,
        rect.bottomRight,
      ].map((point) => point.rotate(rect.center, rotation)).toList();
      return mode == .full
          ? ends.every((point) => isPointInPolygon(polygon, point))
          : isPolygonInPolygon(polygon, ends);
    }
    // Transform the query into unit-circle space. Segment distances give exact
    // ellipse intersections, including point clicks between tessellation steps.
    final points = polygon.map((point) {
      final local = point.rotate(rect.center, -rotation) - rect.center;
      return Offset(local.dx / rx, local.dy / ry);
    }).toList();
    var nearest = points.first.distanceSquared;
    for (var i = 0; i < points.length; i++) {
      final start = points[i], end = points[(i + 1) % points.length];
      final delta = end - start;
      final t = delta.distanceSquared == 0
          ? 0.0
          : (-(start.dx * delta.dx + start.dy * delta.dy) /
                    delta.distanceSquared)
                .clamp(0.0, 1.0);
      nearest = min(nearest, (start + delta * t).distanceSquared);
    }
    final containsCenter = isPointInPolygon(points, Offset.zero);
    final overlaps = containsCenter || nearest <= 1 + 1e-10;
    return switch (mode) {
      .full => containsCenter && nearest >= 1 - 1e-10,
      .touchEdges =>
        overlaps && !points.every((point) => point.distanceSquared < 1 - 1e-10),
      .touchAnywhere => overlaps,
      .none => false,
    };
  }

  @override
  bool hitPolygon(
    List<ui.Offset> polygon, {
    HitElementMode hitElementMode = .touchAnywhere,
  }) {
    if (hitElementMode == .none) return false;
    final center = rect.center;
    if (_isPointShape) return isPointInPolygon(polygon, center);
    switch (element.property.shape) {
      case LineShape():
        final firstPosition = element.firstPosition.toOffset().rotate(
          center,
          rotation,
        );
        final secondPosition = element.secondPosition.toOffset().rotate(
          center,
          rotation,
        );
        final linePoints = [firstPosition, secondPosition];
        final inside = isPolygonInPolygon(polygon, linePoints);
        return switch (hitElementMode) {
          .full =>
            inside &&
                isPointInPolygon(polygon, firstPosition) &&
                isPointInPolygon(polygon, secondPosition),
          .touchEdges || HitElementMode.touchAnywhere => inside,
          _ => false, // this shouldn't happen
        };
      case CircleShape():
        return _hitEllipse(polygon, hitElementMode);
      case RectangleShape():
        final topLeft = rect.topLeft.rotate(center, rotation);
        final topRight = rect.topRight.rotate(center, rotation);
        final bottomLeft = rect.bottomLeft.rotate(center, rotation);
        final bottomRight = rect.bottomRight.rotate(center, rotation);
        final rectPoints = [topLeft, topRight, bottomRight, bottomLeft];
        return hitShape(polygon, rectPoints, hitElementMode);
      case TriangleShape():
        final points = _trianglePoints(rect, element);
        final topCenter = points.tip.rotate(center, rotation);
        final bottomLeft = points.left.rotate(center, rotation);
        final bottomRight = points.right.rotate(center, rotation);
        final triPoints = [topCenter, bottomLeft, bottomRight];
        return hitShape(polygon, triPoints, hitElementMode);
    }
  }
}
