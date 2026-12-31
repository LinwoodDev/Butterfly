part of 'renderer.dart';

/// Native font lookup may substitute a different face or shape a run
/// differently. Only use contours whose ink matches the actual canvas run.
Future<PdfVectorPath?> pdfTextOutline({
  required String content,
  required List<String> families,
  required int weight,
  required double size,
  required double width,
  required Color color,
  required void Function(Canvas canvas, Offset baseline) paint,
  required List<ui.TextBox> Function(int start, int end) boxes,
}) async {
  if (size <= 0 ||
      !size.isFinite ||
      !width.isFinite ||
      content.isEmpty ||
      content.length > 4096 ||
      color.a == 0) {
    return null;
  }
  final advances = <double>[];
  if (RegExp(r'^[\x20-\x7e\xa0-\xff]+$').hasMatch(content)) {
    for (var i = 0; i < content.length; i++) {
      final box = boxes(i, i + 1).singleOrNull;
      if (box == null || box.direction != TextDirection.ltr) break;
      advances.add((box.right - box.left) / size);
    }
  }

  // At least 32 pixels per em to distinguish similar faces. Compare alpha
  // and color coverage in small blocks so a missing glyph in a long run
  // cannot disappear into the average. No comparison bitmap goes into PDF.
  final em = min(64.0, 4096 / (width / size + 2));
  if (em < 32) return null;
  final scale = em / size;
  final w = ((width + 2 * size) * scale).ceil();
  final h = (3 * em).ceil();
  final baseline = Offset(size, size * 2);
  Future<Uint8List?> sample(void Function(Canvas) draw) async {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder)..scale(scale));
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(w, h);
      try {
        final bytes = await image.toByteData();
        return bytes == null ? null : Uint8List.sublistView(bytes);
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  Uint8List? reference;
  for (final family in {...families, if (families.isEmpty) ''}.take(5)) {
    final data = await SysAPI.getTextOutline(
      content,
      family: family,
      fontData: await FontService.fontData(family),
      weight: weight,
      advances: advances.length == content.length ? advances : null,
    );
    if (data == null || data.isEmpty) continue;
    final path = Path(), pdf = PdfVectorPath();
    final unit = size / 1024;
    var i = 0;
    double next() => data[i++] * unit;
    while (i < data.length) {
      final verb = data[i++];
      final length = switch (verb) {
        0 || 1 => 2,
        2 => 6,
        3 => 0,
        4 => 4,
        _ => -1,
      };
      if (length < 0 || i + length > data.length) return null;
      if (verb == 3) {
        path.close();
        pdf.close();
        continue;
      }
      final x = next(), y = next();
      switch (verb) {
        case 0:
          path.moveTo(x, y);
          pdf.moveTo(x, -y);
        case 1:
          path.lineTo(x, y);
          pdf.lineTo(x, -y);
        case 2:
          final x2 = next(), y2 = next(), x3 = next(), y3 = next();
          path.cubicTo(x, y, x2, y2, x3, y3);
          pdf.cubicTo(x, -y, x2, -y2, x3, -y3);
        case 4:
          final x2 = next(), y2 = next();
          path.quadraticBezierTo(x, y, x2, y2);
          pdf.quadraticTo(x, -y, x2, -y2);
      }
    }
    final bounds = path.getBounds().shift(baseline);
    if (!bounds.isFinite ||
        bounds.left < 0 ||
        bounds.top < 0 ||
        bounds.right > width + 2 * size ||
        bounds.bottom > 3 * size) {
      continue;
    }
    reference ??= await sample((canvas) => paint(canvas, baseline));
    if (reference == null) return null;
    final candidate = await sample((canvas) {
      canvas.translate(baseline.dx, baseline.dy);
      canvas.drawPath(path, Paint()..color = color);
    });
    if (candidate != null && _sameInk(reference, candidate, w, h, em.round())) {
      return pdf;
    }
  }
  return null;
}

bool _sameInk(Uint8List a, Uint8List b, int width, int height, int step) {
  var total = 0, delta = 0;
  for (var x = 0; x < width; x += step) {
    var ink = 0, difference = 0;
    for (var y = 0; y < height; y++) {
      final end = (y * width + min(x + step, width)) * 4;
      for (var i = (y * width + x) * 4; i < end; i++) {
        ink += a[i];
        difference += (a[i] - b[i]).abs();
      }
    }
    if (difference > max(255 * 6, ink * .24)) return false;
    total += ink;
    delta += difference;
  }
  return total > 0 && delta < total * .16;
}
