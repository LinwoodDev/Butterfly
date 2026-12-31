part of 'texture.dart';

// Start at the group containing the viewport edge. Use local distances so
// small increments still advance when the document position is very large.
Iterable<double> _lines(
  double offset,
  double length,
  double scale,
  double step,
  int count,
  double gap,
) sync* {
  if (step <= 0 || count <= 0 || gap < 0 || !length.isFinite) return;
  final period = step * count + gap;
  // A single line repeats once per group, including the space after it.
  final spacing = count == 1 ? period : step;
  if (!period.isFinite || !scale.isFinite || spacing * scale < 1) return;
  for (var start = -(offset % period); start < length; start += period) {
    // The first group may extend far beyond the viewport.
    final first = count > 1 && start < 0 ? (-start / step).floor() : 0;
    for (var i = first; i < count; i++) {
      final position = start + i * step;
      if (position >= length) return;
      if (position >= 0) yield position;
    }
  }
}

void drawPatternLines(
  PatternTexture texture,
  double scale,
  Offset offset,
  Size size,
  Offset translation,
  void Function(Offset, Offset, double, SRGBColor) draw,
) {
  for (final x in _lines(
    offset.dx,
    size.width,
    scale,
    texture.boxWidth,
    texture.boxXCount,
    texture.boxXSpace,
  )) {
    draw(
      translation.translate(x, 0),
      translation.translate(x, size.height),
      texture.boxXStroke,
      texture.boxXColor,
    );
  }
  for (final y in _lines(
    offset.dy,
    size.height,
    scale,
    texture.boxHeight,
    texture.boxYCount,
    texture.boxYSpace,
  )) {
    draw(
      translation.translate(0, y),
      translation.translate(size.width, y),
      texture.boxYStroke,
      texture.boxYColor,
    );
  }
}

void drawPatternTextureOnCanvas(
  PatternTexture texture,
  Canvas canvas,
  double scale,
  Offset offset,
  Size size, [
  Offset translation = .zero,
]) {
  final paint = Paint()..color = texture.boxColor.toColor();
  canvas.drawRect(translation & size, paint);
  drawPatternLines(texture, scale, offset, size, translation, (
    a,
    b,
    stroke,
    color,
  ) {
    canvas.drawLine(
      a,
      b,
      paint
        ..strokeWidth = stroke
        ..color = color.toColor(),
    );
  });
}

void drawPatternTextureOnSvg(
  PatternTexture texture,
  XmlDocument xml,
  double scale,
  Offset offset,
  Size size, [
  Offset translation = .zero,
]) {
  final group = xml
      .getOrCreateElement('svg')
      .createElement('g', id: 'pattern-texture-${createUniqueId()}');
  group.createElement(
    'rect',
    attributes: {
      'x': '${translation.dx}',
      'y': '${translation.dy}',
      'width': '${size.width}',
      'height': '${size.height}',
      'fill': texture.boxColor.toHexString(alpha: false),
      'fill-opacity': '${texture.boxColor.a / 255}',
    },
  );
  drawPatternLines(texture, scale, offset, size, translation, (
    a,
    b,
    stroke,
    color,
  ) {
    group.createElement(
      'line',
      attributes: {
        'x1': '${a.dx}',
        'y1': '${a.dy}',
        'x2': '${b.dx}',
        'y2': '${b.dy}',
        'stroke': color.toHexString(alpha: false),
        'stroke-opacity': '${color.a / 255}',
        'stroke-width': '$stroke',
      },
    );
  });
}
