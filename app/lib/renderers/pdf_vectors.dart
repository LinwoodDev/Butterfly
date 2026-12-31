part of 'renderer.dart';

PdfRgba _rgba(SRGBColor color) => PdfRgba(color.r, color.g, color.b, color.a);

extension PdfShapePaint on PathShape {
  ElementPaint get fillPaint => switch (this) {
    CircleShape(:final fillPaint) ||
    RectangleShape(:final fillPaint) ||
    TriangleShape(:final fillPaint) => fillPaint,
    LineShape() => const ElementPaint.solid(color: SRGBColor.transparent),
  };
}

bool _solid(ElementPaint paint) =>
    paint is SolidElementPaint && paint.blur == 0;

PdfAffineTransform _translate(Offset p) =>
    PdfAffineTransform.translation(p.dx, p.dy);

/// Maps canvas coordinates to the output page. Individual paths stay near
/// their origin, just like the canvas painter, for precision on large boards.
class PdfVectorPainter {
  PdfVectorPainter(this.matrix, this.context, {this.editableInk = false});
  final SvgRenderContext context;
  final PdfAffineTransform matrix;
  final bool editableInk;

  PdfAffineTransform _transform(Renderer renderer, Offset origin) {
    final center = renderer.rect!.center;
    return matrix
        .multiply(_translate(center))
        .multiply(PdfAffineTransform.rotation(renderer.rotation * pi / 180))
        .multiply(PdfAffineTransform(1, 0, renderer.shear, 1, 0, 0))
        .multiply(_translate(origin - center));
  }

  /// A null result asks the caller to paint this element as an image.
  List<PdfObjectCommand>? draw(Renderer renderer, NoteData document) =>
      switch (renderer) {
        PenRenderer r =>
          _pen(r) ??
              _gradient(
                r,
                document,
                r.element.property.paint,
                r.element.property.fillPaint,
              ),
        ShapeRenderer r =>
          _shape(r) ??
              _gradient(
                r,
                document,
                r.element.property.paint,
                r.element.property.shape.fillPaint,
              ),
        PolygonRenderer r =>
          _polygon(r) ??
              _gradient(
                r,
                document,
                r.element.property.paint,
                r.element.property.fillPaint,
              ),
        _ => null,
      };

  // Reuse the canvas renderer's SVG geometry and gradient definitions.
  // The local viewBox keeps PDF shadings independent of canvas coordinates.
  List<PdfObjectCommand>? _gradient(
    Renderer renderer,
    NoteData document,
    ElementPaint stroke,
    ElementPaint fill,
  ) {
    if (stroke is! GradientElementPaint && fill is! GradientElementPaint) {
      return null;
    }
    for (final paint in [stroke, fill]) {
      if (_solid(paint)) continue;
      if (paint is! GradientElementPaint || paint.blur != 0) return null;
      final gradient = paint.gradient;
      if (gradient is RadialElementGradient &&
          (gradient.focalRadius ?? 0) != 0) {
        return null;
      }
    }
    final rect = renderer.rect!;
    if (rect.isEmpty || !rect.isFinite) return null;
    final box = rect.inflate(1);
    final xml = XmlDocument();
    xml.createElement(
      'svg',
      attributes: {
        'xmlns': 'http://www.w3.org/2000/svg',
        'viewBox': '${box.left} ${box.top} ${box.width} ${box.height}',
      },
    );
    renderer.buildSvg(xml, document, const DocumentPage(), box, context);
    final drawing = PdfSvg.tryParse(xml.toXmlString());
    if (drawing == null || !drawing.fitsViewport) return null;
    return drawing.draw(transform: _transform(renderer, box.topLeft));
  }

  // PDFium does not apply Flutter's shaping. Keep searchable runs where
  // possible and verify system font outlines against the laid-out label.
  Future<List<PdfObjectCommand>?> label(
    TextRenderer r,
    NoteData document,
  ) async {
    final paragraph = r.getParagraph(document);
    final span = paragraph.textSpans.singleOrNull;
    final painter = r._tp;
    if (span is! text.TextSpan || painter == null) {
      return null;
    }
    final styles = r._getStyle();
    final parent = styles.resolveParagraphProperty(paragraph.property);
    final style =
        styles.resolveSpanProperty(span.property) ??
        const text.DefinedSpanProperty();
    final family = style.getFontFamily(
      parent,
      styles?.fontFamily ?? kDefaultFontFamily,
    );
    if (style.getLetterSpacing(parent) != 0 ||
        style.getUnderline(parent) ||
        style.getLineThrough(parent) ||
        style.getOverline(parent) ||
        style.getBackgroundColor(parent).a != 0 ||
        parent?.alignment == text.HorizontalAlignment.justify) {
      return null;
    }
    final origin = r.element.getOffset(r.rect.height).toOffset();
    final transform = _transform(r, origin);
    final commands = <PdfObjectCommand>[];
    painter.layout(maxWidth: r.rect.width);
    final lines = painter.computeLineMetrics();
    final color = style.getColor(parent, r.element.foreground);
    final size = style.getSize(parent) * r.scale.abs();
    final italic = style.getItalic(parent);
    final weight = style.getFontWeight(parent);
    if ((family != kDefaultFontFamily && (family != 'Comfortaa' || italic)) ||
        weight != text.kFontWeightNormal ||
        !RegExp(r'^[\x20-\x7e\xa0-\xff\n]*$').hasMatch(span.text)) {
      final line = lines.singleOrNull;
      if (line == null || italic) return null;
      final anchor = Offset(
        line.left,
        painter.computeDistanceToActualBaseline(TextBaseline.alphabetic),
      );
      final outline = await pdfTextOutline(
        content: span.text,
        families: [
          family,
          ...style.getFontFamilyFallback(
            parent,
            styles?.fontFamilyFallback ?? const [],
          ),
        ],
        weight: (weight + 1) * 100,
        size: size,
        width: line.width,
        color: color.toColor(),
        boxes: (start, end) => painter.getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: end),
        ),
        paint: (canvas, baseline) => painter.paint(canvas, baseline - anchor),
      );
      if (outline == null) return null;
      return [
        PdfDrawPath(
          outline,
          fill: _rgba(color),
          transform: transform.multiply(
            PdfAffineTransform(1, 0, 0, -1, anchor.dx, anchor.dy),
          ),
        ),
      ];
    }
    final data = await FontService.fontData(family, italic: italic);
    if (data == null) return null;
    for (final line in lines) {
      final range = painter.getLineBoundary(
        painter.getPositionForOffset(
          Offset(line.left + line.width / 2, line.baseline - line.ascent / 2),
        ),
      );
      if (range.isCollapsed) continue;
      final content = range.textInside(span.text).trimRight();
      if (content.isEmpty) continue;
      commands.add(
        PdfDrawText(
          content,
          fontData: data,
          fontSize: size,
          color: _rgba(color),
          transform: transform.multiply(
            PdfAffineTransform(1, 0, 0, -1, line.left, line.baseline),
          ),
        ),
      );
    }
    return commands;
  }

  List<PdfObjectCommand>? _pen(PenRenderer r) {
    final e = r.element, p = e.property;
    if (e.points.isEmpty) return [];
    if (!_solid(p.paint) || !_solid(p.fillPaint)) return null;
    final origin = r._pointRect.center;
    final transform = _transform(r, origin);
    final output = <PdfObjectCommand>[];
    final fill = _rgba(p.fillPaint.previewColor);
    if (fill.alpha > 0) {
      final first = e.points.first;
      final path = PdfVectorPath()
        ..moveTo(first.x - origin.dx, first.y - origin.dy);
      for (final pt in e.points.skip(1)) {
        path.lineTo(pt.x - origin.dx, pt.y - origin.dy);
      }
      output.add(PdfDrawPath(path..close(), fill: fill, transform: transform));
    }
    final color = _rgba(p.paint.previewColor);
    if (color.alpha == 0) return output;
    final points = r._getOutlinePoints();
    if (points.isEmpty) return output;
    final ink =
        editableInk &&
        color.alpha == 255 &&
        fill.alpha == 0 &&
        points.length > 1;
    PdfPoint map(Offset p) {
      final point = PdfPoint(p.dx, p.dy);
      return ink ? transform.apply(point) : point;
    }

    final outline = PdfVectorPath();
    final a = map(points.first);
    if (points.length == 1) {
      outline.addEllipse(a.x - 1, a.y - 1, 2, 2);
    } else {
      outline.moveTo(a.x, a.y);
      for (final (control, end) in r._outlineCurves(points)) {
        final c = map(control), b = map(end);
        outline.quadraticTo(c.x, c.y, b.x, b.y);
      }
      outline.close();
    }
    if (ink) {
      final rect = r.rect.shift(-origin);
      final stroke = [for (final pt in e.points) map(pt.toOffset() - origin)];
      if (stroke.length == 1) stroke.add(stroke.first);
      output.add(
        PdfAddAnnotation(
          PdfAnnotationSpec(
            type: PdfAnnotationType.ink,
            bounds: transform.transformRect(
              PdfRect(rect.left, rect.bottom, rect.right, rect.top),
            ),
            color: color,
            inkStrokes: [stroke],
            inkOutline: outline,
          ),
        ),
      );
    } else {
      output.add(PdfDrawPath(outline, fill: color, transform: transform));
    }
    return output;
  }

  List<PdfObjectCommand>? _shape(ShapeRenderer r) {
    final e = r.element, p = e.property, shape = p.shape;
    if (!_solid(p.paint) || !_solid(shape.fillPaint)) {
      return null;
    }
    final origin = r.rect.center, w = p.strokeWidth;
    final rect = r.rect.shift(-origin).deflate(w / 2);
    final path = PdfVectorPath();
    if (rect.isEmpty && shape is! LineShape) return null;
    switch (shape) {
      case RectangleShape():
        _rectangle(path, rect, shape);
      case CircleShape():
        path.addEllipse(rect.left, rect.top, rect.width, rect.height);
      case TriangleShape():
        final pts = _trianglePoints(rect, e);
        path
            .moveTo(pts.tip.dx, pts.tip.dy)
            .lineTo(pts.right.dx, pts.right.dy)
            .lineTo(pts.left.dx, pts.left.dy)
            .close();
      case LineShape():
        final a = e.firstPosition.toOffset() - origin,
            b = e.secondPosition.toOffset() - origin;
        path.moveTo(a.dx, a.dy).lineTo(b.dx, b.dy);
    }
    final fill = shape.fillPaint.previewColor.a > 0
        ? _rgba(shape.fillPaint.previewColor)
        : null;
    final stroke = w > 0 && p.paint.previewColor.a > 0
        ? _rgba(p.paint.previewColor)
        : null;
    if (stroke == null && fill == null) return [];
    return [
      PdfDrawPath(
        path,
        stroke: stroke,
        fill: fill,
        strokeWidth: w,
        dashes: p.strokeStyle == .dotted
            ? [w * p.dashMultiplier, 2 * w * p.gapMultiplier]
            : const [],
        transform: _transform(r, origin),
      ),
    ];
  }

  void _rectangle(PdfVectorPath path, Rect rect, RectangleShape shape) {
    Radius radius(double percentage) =>
        Radius.circular(percentage * rect.shortestSide / 100);
    final rounded = RRect.fromRectAndCorners(
      rect,
      topLeft: radius(shape.topLeftCornerRadius),
      topRight: radius(shape.topRightCornerRadius),
      bottomLeft: radius(shape.bottomLeftCornerRadius),
      bottomRight: radius(shape.bottomRightCornerRadius),
    ).scaleRadii();
    if (rounded.isRect) {
      path.addRect(rect.left, rect.top, rect.width, rect.height);
      return;
    }
    // Same quarter-circle approximation as PdfVectorPath.addEllipse.
    const k = 1 - .5522847498307936;
    final l = rect.left, t = rect.top, r = rect.right, b = rect.bottom;
    final tl = rounded.tlRadiusX,
        tr = rounded.trRadiusX,
        br = rounded.brRadiusX,
        bl = rounded.blRadiusX;
    path
        .moveTo(l + tl, t)
        .lineTo(r - tr, t)
        .cubicTo(r - k * tr, t, r, t + k * tr, r, t + tr)
        .lineTo(r, b - br)
        .cubicTo(r, b - k * br, r - k * br, b, r - br, b)
        .lineTo(l + bl, b)
        .cubicTo(l + k * bl, b, l, b - k * bl, l, b - bl)
        .lineTo(l, t + tl)
        .cubicTo(l, t + k * tl, l + k * tl, t, l + tl, t)
        .close();
  }

  List<PdfObjectCommand>? _polygon(PolygonRenderer r) {
    final pts = r.element.points, p = r.element.property;
    if (pts.isEmpty) return [];
    if (!_solid(p.paint) || !_solid(p.fillPaint)) return null;
    final origin = pts.first.toPoint().toOffset();
    final path = PdfVectorPath()..moveTo(0, 0);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1], b = pts[i];
      if (a.handleOut == null && b.handleIn == null) {
        path.lineTo(b.x - origin.dx, b.y - origin.dy);
      } else {
        path.cubicTo(
          (a.handleOut?.x ?? a.x) - origin.dx,
          (a.handleOut?.y ?? a.y) - origin.dy,
          (b.handleIn?.x ?? b.x) - origin.dx,
          (b.handleIn?.y ?? b.y) - origin.dy,
          b.x - origin.dx,
          b.y - origin.dy,
        );
      }
    }
    if (pts.length > 2 &&
        (pts.last.toPoint().toOffset() - origin).distance < 1) {
      path.close();
    }
    return [
      PdfDrawPath(
        path,
        fill: _rgba(p.fillPaint.previewColor),
        stroke: _rgba(p.paint.previewColor),
        strokeWidth: p.strokeWidth,
        transform: _transform(r, origin),
      ),
    ];
  }

  PdfAffineTransform placement(PdfRenderer r, PdfPage source) {
    final size = r._signedSize;
    return _transform(r, r.element.position.toOffset()).multiply(
      PdfAffineTransform.scale(size.dx / source.width, size.dy / source.height),
    );
  }

  List<PdfObjectCommand>? svg(SvgRenderer r, PdfSvg? drawing) {
    if (drawing == null || r.rect.isEmpty) return null;
    final e = r.element;
    final scale = PdfAffineTransform.scale(
      (e.width.isNegative ? -r.rect.width : r.rect.width) / drawing.width,
      (e.height.isNegative ? -r.rect.height : r.rect.height) / drawing.height,
    );
    return drawing.draw(
      transform: _transform(r, e.position.toOffset()).multiply(scale),
    );
  }

  List<PdfObjectCommand>? svgBackground(
    SvgBackground tile,
    PdfSvg? drawing,
    Rect bounds,
  ) {
    if (drawing == null ||
        tile.width != drawing.width ||
        tile.height != drawing.height) {
      return null;
    }
    final width = tile.width * tile.scaleX, height = tile.height * tile.scaleY;
    if (width <= 0 || height <= 0) return null;
    // Only copy complete tiles. A clipped tile may contain hidden artwork.
    final grid = [
      bounds.left / width,
      bounds.top / height,
      bounds.width / width,
      bounds.height / height,
    ];
    if (grid.any((v) => !v.isFinite || (v - v.round()).abs() > 1e-8)) {
      return null;
    }
    // PDFium expands each repetition into independent path objects.
    final count = grid[2] * grid[3];
    if (count > 1 && count * drawing.segmentCount > 50000) return null;
    final columns = grid[2].round(), rows = grid[3].round();
    if (columns == 0 || rows == 0) return null;
    final scale = PdfAffineTransform.scale(tile.scaleX, tile.scaleY);
    return [
      for (var x = 0; x < columns; x++)
        for (var y = 0; y < rows; y++)
          ...drawing.draw(
            transform: matrix
                .multiply(
                  _translate(bounds.topLeft + Offset(x * width, y * height)),
                )
                .multiply(scale),
          ),
    ];
  }

  PdfAffineTransform imagePlacement(ImageRenderer r) {
    final size = r._signedSize;
    return _transform(
      r,
      r.element.position.toOffset(),
    ).multiply(PdfAffineTransform(size.dx, 0, 0, -size.dy, 0, size.dy));
  }

  List<PdfObjectCommand> pattern(
    PatternTexture texture,
    Rect rect,
    double zoom,
  ) {
    final m = matrix.multiply(_translate(rect.topLeft));
    final paths = <(double, SRGBColor), PdfVectorPath>{};
    drawPatternLines(texture, zoom, rect.topLeft, rect.size, Offset.zero, (
      a,
      b,
      width,
      color,
    ) {
      final path = paths.putIfAbsent((width, color), PdfVectorPath.new);
      path.moveTo(a.dx, a.dy).lineTo(b.dx, b.dy);
    });
    return [
      if (texture.boxColor.a > 0)
        PdfDrawPath(
          PdfVectorPath()..addRect(0, 0, rect.width, rect.height),
          fill: _rgba(texture.boxColor),
          transform: m,
        ),
      for (final entry in paths.entries)
        PdfDrawPath(
          entry.value,
          stroke: _rgba(entry.key.$2),
          strokeWidth: entry.key.$1,
          lineCap: 0,
          transform: m,
        ),
    ];
  }
}
