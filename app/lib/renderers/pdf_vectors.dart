part of 'renderer.dart';

PdfRgba _rgba(SRGBColor color) => PdfRgba(color.r, color.g, color.b, color.a);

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

  (ElementPaint, ElementPaint)? _paints(Renderer renderer) =>
      switch (renderer) {
        PenRenderer r => (
          r.element.property.paint,
          r.element.property.fillPaint,
        ),
        ShapeRenderer r => (r.element.property.paint, r._shapeFillPaint),
        PolygonRenderer r => (
          r.element.property.paint,
          r.element.property.fillPaint,
        ),
        _ => null,
      };

  double blur(Renderer renderer) => switch (_paints(renderer)) {
    (final stroke, final fill) => max(stroke.blur, fill.blur),
    null => 0,
  };

  /// Use the same geometry and paint definitions as SVG export. Only
  /// editable ink needs the original centerline in addition to the outline.
  List<PdfObjectCommand>? draw(Renderer renderer, NoteData document) {
    final paints = _paints(renderer);
    if (paints == null) return null;
    final (stroke, fill) = paints;
    for (final paint in [stroke, fill]) {
      if (paint.blur != 0) return null;
      if (paint is SolidElementPaint) continue;
      if (paint is! GradientElementPaint) return null;
      final gradient = paint.gradient;
      if (gradient is RadialElementGradient &&
          (gradient.focalRadius ?? 0) != 0) {
        return null;
      }
    }
    if (editableInk &&
        renderer is PenRenderer &&
        stroke is SolidElementPaint &&
        stroke.color.a == 255 &&
        fill.previewColor.a == 0) {
      final ink = _ink(renderer, stroke.color);
      if (ink != null) return [ink];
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
    final lines = r._exportLines(painter);
    final color = style.getColor(parent, r.element.foreground);
    final size = style.getSize(parent) * r.scale.abs();
    final italic = style.getItalic(parent);
    final weight = style.getFontWeight(parent);
    if ((family != kDefaultFontFamily && (family != 'Comfortaa' || italic)) ||
        weight != text.kFontWeightNormal ||
        !RegExp(r'^[\x20-\x7e\xa0-\xff\n]*$').hasMatch(span.text)) {
      final line = lines.singleOrNull?.$1;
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
    for (final (line, range) in lines) {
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

  PdfAddAnnotation? _ink(PenRenderer r, SRGBColor color) {
    final points = r._getOutlinePoints();
    if (points.length < 2) return null;
    final origin = r._pointRect.center;
    final transform = _transform(r, origin);
    PdfPoint map(Offset p) => transform.apply(PdfPoint(p.dx, p.dy));
    final first = map(points.first);
    final outline = PdfVectorPath()..moveTo(first.x, first.y);
    for (final (control, end) in r._outlineCurves(points)) {
      final c = map(control), b = map(end);
      outline.quadraticTo(c.x, c.y, b.x, b.y);
    }
    final rect = r.rect.shift(-origin);
    final stroke = [
      for (final pt in r.element.points) map(pt.toOffset() - origin),
    ];
    if (stroke.length == 1) stroke.add(stroke.first);
    return PdfAddAnnotation(
      PdfAnnotationSpec(
        type: PdfAnnotationType.ink,
        bounds: transform.transformRect(
          PdfRect(rect.left, rect.bottom, rect.right, rect.top),
        ),
        color: _rgba(color),
        inkStrokes: [stroke],
        inkOutline: outline..close(),
      ),
    );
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
