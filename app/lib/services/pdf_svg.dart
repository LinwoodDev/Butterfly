part of 'batch_export.dart';

/// Keep the same font lookup and drawing coordinates as flutter_svg. System
/// font enumeration provides family names, not the font used for each glyph.
class _PdfSvgAssets {
  _PdfSvgAssets(this.document);
  final NoteData document;
  final _drawings = <(String, double), Future<PdfSvg?>>{};

  Future<PdfSvg?> element(SvgRenderer renderer, double scale) {
    final viewport = renderer.pictureInfo?.size;
    if (viewport != null && !viewport.isEmpty) {
      scale *= math.max(
        renderer.rect.width / viewport.width,
        renderer.rect.height / viewport.height,
      );
    }
    return load(renderer.element.source, scale);
  }

  Future<PdfSvg?> load(String source, double pixelScale) =>
      _drawings.putIfAbsent((source, pixelScale), () async {
        final data = getDataFromSource(document, source);
        if (data == null) return null;
        final svg = await PdfSvg.tryParseWithText(
          normalizeSvgBytes(data),
          resolveText: (content, family, size, weight, color) =>
              _text(content, family, size, weight, color, pixelScale),
        );
        // A visible SVG can include hidden paths beyond its viewBox. A PDF
        // page boundary alone would leave this data in a cropped export.
        return svg != null && svg.fitsViewport ? svg : null;
      });

  Future<PdfSvgTextMetrics?> _text(
    String content,
    String? family,
    double size,
    int weight,
    PdfRgba color,
    double pixelScale,
  ) async {
    final families = (family ?? '')
        .split(',')
        .map((name) {
          name = name.trim();
          if (name.length >= 2 &&
              (name.startsWith('"') || name.startsWith("'")) &&
              name.endsWith(name[0])) {
            return name.substring(1, name.length - 1).trim();
          }
          return name;
        })
        .where((s) => s.isNotEmpty)
        .toList();

    Paragraph layout(List<String> names) {
      final builder = ParagraphBuilder(
        ParagraphStyle(
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.left,
        ),
      );
      builder.pushStyle(
        TextStyle(
          fontFamily: names.firstOrNull,
          fontFamilyFallback: names.length > 1 ? names.sublist(1) : null,
          fontSize: size,
          fontWeight: FontWeight.values[weight ~/ 100 - 1],
          color: Color.fromARGB(
            color.alpha,
            color.red,
            color.green,
            color.blue,
          ),
        ),
      );
      builder.addText(content);
      return builder.build()
        ..layout(const ParagraphConstraints(width: double.infinity));
    }

    final paragraph = layout(families);
    try {
      final width = paragraph.maxIntrinsicWidth;
      final ascent = paragraph.alphabeticBaseline;
      final descent = paragraph.height - ascent;
      if (!width.isFinite ||
          !paragraph.height.isFinite ||
          paragraph.numberOfLines != 1) {
        return null;
      }
      PdfDrawImage? image;
      // PDFium does not shape complex scripts or apply variable font axes.
      // For implicit fonts and fallback chains, compare Flutter's actual
      // output before choosing an embeddable family.
      if (weight == 400 &&
          RegExp(r'^[\x20-\x7e\xa0-\xff]+$').hasMatch(content)) {
        final candidates = {
          ...families.where((name) => name == 'Roboto' || name == 'Comfortaa'),
          'Roboto',
        };
        for (final name in candidates) {
          if (families.firstOrNull != name) {
            final candidate = layout([name]);
            try {
              if (candidate.maxIntrinsicWidth != width ||
                  candidate.alphabeticBaseline != ascent ||
                  candidate.height != paragraph.height) {
                continue;
              }
              image ??= await _renderRun(paragraph, size, pixelScale);
              final reference = await _renderRun(candidate, size, pixelScale);
              if (image == null ||
                  reference == null ||
                  !listEquals(image.rgba, reference.rgba)) {
                continue;
              }
            } finally {
              candidate.dispose();
            }
          }
          final font = await FontService.fontData(name);
          if (font == null) continue;
          return PdfSvgTextMetrics(
            width: width,
            ascent: ascent,
            descent: descent,
            fontData: font,
          );
        }
      }

      final outline = await pdfTextOutline(
        content: content,
        families: families,
        weight: weight,
        size: size,
        width: width,
        color: Color.fromARGB(color.alpha, color.red, color.green, color.blue),
        boxes: paragraph.getBoxesForRange,
        paint: (canvas, baseline) =>
            canvas.drawParagraph(paragraph, baseline - Offset(0, ascent)),
      );
      if (outline != null) {
        return PdfSvgTextMetrics(
          width: width,
          ascent: ascent,
          descent: descent,
          outline: outline,
        );
      }
      image ??= await _renderRun(paragraph, size, pixelScale);
      if (image == null) return null;
      return PdfSvgTextMetrics(
        width: width,
        ascent: ascent,
        descent: descent,
        image: image,
      );
    } finally {
      paragraph.dispose();
    }
  }

  // Isolate only this run, including glyph overhang, without flattening
  // adjacent paths, gradients or other searchable text.
  Future<PdfDrawImage?> _renderRun(
    Paragraph paragraph,
    double size,
    double pixelScale,
  ) async {
    final scale = math.max(2.0, pixelScale);
    final margin = size / 2;
    final w = ((paragraph.maxIntrinsicWidth + 2 * margin) * scale).ceil();
    final h = ((paragraph.height + 2 * margin) * scale).ceil();
    if (w <= 0 || h <= 0 || w > 8192 || h > 8192 || w * h > 4000000) {
      return null;
    }
    final recorder = PictureRecorder();
    Canvas(recorder)
      ..scale(scale)
      ..drawParagraph(paragraph, Offset(margin, margin));
    final picture = recorder.endRecording();
    try {
      return await VectorPdfWriter._image(
        await picture.toImage(w, h),
        PdfAffineTransform(
          w / scale,
          0,
          0,
          h / scale,
          -margin,
          paragraph.alphabeticBaseline + margin - h / scale,
        ),
      );
    } finally {
      picture.dispose();
    }
  }
}
