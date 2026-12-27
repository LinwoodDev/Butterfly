part of '../renderer.dart';

abstract class GenericTextRenderer<T extends LabelElement> extends Renderer<T> {
  @override
  Rect rect;
  TextPainter? _tp;
  LabelContext? get context;
  final _latexRunner = LatestAsyncRunner();
  final Map<int, (ui.Image, double)> _renderedLatex = {};
  bool _latexLayoutPending = false;

  GenericTextRenderer(super.element, [super.layer])
    : rect = Rect.fromCenter(
        center: element.position.toOffset(),
        width: 0,
        height: 0,
      );

  double get scale => element.scale;

  text.TextParagraph getParagraph(NoteData document);

  void _createTool(text.TextParagraph paragraph) {
    _tp ??= context?.textPainter ?? TextPainter();
    _tp?.textDirection = element is TextElement
        ? textDirectionFor(paragraph.text) ?? TextDirection.ltr
        : TextDirection.ltr;
    _tp?.textScaler = TextScaler.linear(scale.abs());
    final styleSheet = _getStyle();
    final style =
        styleSheet.resolveParagraphProperty(paragraph.property) ??
        const text.DefinedParagraphProperty();
    final dimensions = <PlaceholderDimensions>[];
    _tp?.text = switch (paragraph) {
      text.TextParagraph p => TextSpan(
        children: p.textSpans
            .mapIndexed((i, e) => _createSpan(dimensions, i, e, style))
            .toList(),
        style: style.span.toFlutter(
          null,
          element.foreground,
          styleSheet?.fontFamily ?? kDefaultFontFamily,
          styleSheet?.fontFamilyFallback ?? const [],
        ),
      ),
    };
    _tp?.setPlaceholderDimensions(dimensions);
    _tp?.textAlign = style.alignment.toFlutter();
    _tp?.layout(maxWidth: element.getMaxWidth(area));
  }

  text.TextStyleSheet? _getStyle() => element.styleSheet?.item;

  InlineSpan _createSpan(
    List<PlaceholderDimensions> dimensions,
    int index,
    text.InlineSpan span, [
    text.DefinedParagraphProperty? parent,
  ]) {
    final styleSheet = _getStyle();
    final style = styleSheet
        .resolveSpanProperty(span.property)
        ?.toFlutter(
          parent,
          element.foreground,
          styleSheet?.fontFamily ?? kDefaultFontFamily,
          styleSheet?.fontFamilyFallback ?? const [],
        );
    switch (span) {
      case text.TextSpan():
        return TextSpan(text: span.text, style: style);
      case text.MathTextSpan():
        if (context != null) {
          return TextSpan(text: span.text, style: style);
        }
        final (element, scale) = _renderedLatex[index] ?? (null, 1.0);
        final size =
            Size(
              element?.width.toDouble() ?? 0,
              element?.height.toDouble() ?? 0,
            ) /
            scale;
        dimensions.add(
          PlaceholderDimensions(
            size: size,
            alignment: PlaceholderAlignment.middle,
            baseline: TextBaseline.alphabetic,
          ),
        );
        return WidgetSpan(
          child: RawImage(image: element),
          style: style,
          alignment: PlaceholderAlignment.middle,
          baseline: TextBaseline.alphabetic,
        );
    }
  }

  List<Rect> _specialPlaceholders = [];

  @override
  Future<void> setup(
    TransformCubit transformCubit,
    NoteData document,
    AssetService assetService,
    DocumentPage page,
  ) async {
    final paragraph = getParagraph(document);
    await super.setup(transformCubit, document, assetService, page);
    if (_latexRunner.isDisposed) return;
    _createTool(paragraph);
    _updateRect();
    _specialPlaceholders = _getSpecialPlaceholders(paragraph);
  }

  void layoutForEditing(NoteData document, DocumentPage page) {
    _updateArea(page);
    _createTool(getParagraph(document));
  }

  void useEditingLayout(NoteData document) {
    _tp = context!.textPainter;
    _updateRect();
    _specialPlaceholders = _getSpecialPlaceholders(getParagraph(document));
  }

  @override
  bool onAreaUpdate(NoteData document, DocumentPage page, Area? area) {
    super.onAreaUpdate(document, page, area);
    _tp?.layout(maxWidth: element.getMaxWidth(area));
    _updateRect();
    return true;
  }

  void _updateRect() {
    rect = Rect.fromLTWH(
      element.position.x,
      element.position.y,
      _tp?.width ?? 0,
      element.getHeight(_tp?.height ?? 0),
    );
  }

  Widget _buildLatexElement(
    text.TextStyleSheet? styleSheet,
    text.DefinedParagraphProperty paragraphStyle,
    text.MathTextSpan span,
  ) => Padding(
    padding: const EdgeInsets.all(1),
    child: Math.tex(
      span.text,
      textStyle:
          (styleSheet.resolveSpanProperty(span.property) ??
                  const text.DefinedSpanProperty())
              .toFlutter(
                paragraphStyle,
                element.foreground,
                styleSheet?.fontFamily ?? kDefaultFontFamily,
                styleSheet?.fontFamilyFallback ?? const [],
              ),
    ),
  );

  Future<void> _renderLatex(
    text.TextParagraph paragraph,
    CameraTransform transform,
  ) {
    final styleSheet = _getStyle();
    final paragraphStyle =
        styleSheet.resolveParagraphProperty(paragraph.property) ??
        const text.DefinedParagraphProperty();
    // A subpixel raster rounds up to one pixel, inflating the placeholder
    // when converted back to document units. Keep at least native resolution.
    final rasterScale = (scale.abs() * transform.pixelRatio * transform.size)
        .clamp(1.0, 16.0);
    final pixelRatio = rasterScale / scale.abs();
    return _latexRunner.run(
      (operation) async {
        final images = <int, (ui.Image, double)>{};
        for (final (index, span) in paragraph.textSpans.indexed) {
          if (operation.isCanceled) break;
          if (span is! text.MathTextSpan || _renderedLatex.containsKey(index)) {
            continue;
          }
          try {
            final widget = _buildLatexElement(styleSheet, paragraphStyle, span);
            final image = await renderWidget(widget, pixelRatio: rasterScale);
            images[index] = (image, pixelRatio);
          } catch (_) {}
        }
        return images;
      },
      onCompleted: (images) {
        _renderedLatex.addAll(images);
        // The latest pass also finishes layout if it superseded onVisible.
        if (!_latexLayoutPending) return;
        _latexLayoutPending = false;
        _createTool(paragraph);
        _updateRect();
      },
      onDiscarded: _disposeLatexImages,
    );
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
    final tp = _tp;
    if (tp == null || tp.text == null) return;
    if (context == null) tp.layout(maxWidth: rect.width);
    tp.paint(canvas, element.getOffset(rect.height).toOffset());
    final placeholders = tp.inlinePlaceholderBoxes ?? [];
    final orderedRendered = _renderedLatex.entries
        .sorted((a, b) => a.key.compareTo(b.key))
        .map((e) => e.value)
        .toList();
    for (int i = 0; i < placeholders.length; i++) {
      if (i >= orderedRendered.length) continue;
      final placeholder = placeholders[i];
      final (image, _) = orderedRendered[i];
      final rect = placeholder.toRect().shift(element.position.toOffset());
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        rect,
        Paint(),
      );
    }
    if (context != null) {
      for (final special in _specialPlaceholders) {
        final rrect = RRect.fromRectAndRadius(
          special.shift(element.position.toOffset()).inflate(1),
          const Radius.circular(2),
        );
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = Colors.blue.withValues(alpha: 0.8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = Colors.blue.withValues(alpha: 0.2)
            ..style = PaintingStyle.fill,
        );
      }
    }
  }

  List<Rect> _getSpecialPlaceholders(text.TextParagraph paragraph) {
    final tp = _tp;
    if (tp == null || tp.text == null) return [];
    final placeholders = <Rect>[];
    // Get all math spans and get the placeholders for them inside textpainter
    var currentIndex = 0;
    for (final span in paragraph.textSpans) {
      if (span is text.MathTextSpan) {
        final boxes = tp.getBoxesForSelection(
          TextSelection(
            baseOffset: currentIndex,
            extentOffset: currentIndex + span.text.length,
          ),
        );
        placeholders.addAll(boxes.map((e) => e.toRect()));
      }
      currentIndex += span.text.length;
    }
    return placeholders;
  }

  @override
  void buildSvg(
    XmlDocument xml,
    NoteData document,
    DocumentPage page,
    Rect viewportRect, {
    double zoom = 1,
  }) {
    final svg = xml.getElement('svg');
    final painter = _tp;
    if (!rect.overlaps(viewportRect) || svg == null || painter?.text == null) {
      return;
    }
    final paragraph = getParagraph(document);
    painter!.layout(maxWidth: rect.width);
    final rtl = painter.textDirection == TextDirection.rtl;
    final origin = element.getOffset(rect.height);
    final styles = _getStyle();
    final paragraphStyle = styles.resolveParagraphProperty(paragraph.property);
    var spanIndex = 0;
    var spanStart = 0;
    for (final line in painter.computeLineMetrics()) {
      // Reuse the editor's wrapping, horizontal alignment and baselines.
      final position = painter.getPositionForOffset(
        Offset(line.left + line.width / 2, line.baseline - line.ascent / 2),
      );
      final range = painter.getLineBoundary(position);
      if (range.isCollapsed) continue;
      final textElement = svg.createElement(
        'text',
        attributes: {
          if (rtl) 'direction': 'rtl',
          'x': '${origin.x + line.left + (rtl ? line.width : 0)}',
          'y': '${origin.y + line.baseline}',
          'xml:space': 'preserve',
        },
      );
      while (spanIndex < paragraph.textSpans.length && spanStart < range.end) {
        final span = paragraph.textSpans[spanIndex];
        // TextPainter counts an inline math placeholder as one character.
        final mathPlaceholder = span is text.MathTextSpan && context == null;
        final spanEnd = spanStart + (mathPlaceholder ? 1 : span.length);
        final start = max(spanStart, range.start);
        final end = min(spanEnd, range.end);
        if (start < end) {
          final style =
              styles.resolveSpanProperty(span.property) ??
              const text.DefinedSpanProperty();
          final color = style.getColor(paragraphStyle, element.foreground);
          final content = mathPlaceholder
              ? span.text
              : span.text.substring(start - spanStart, end - spanStart);
          final css = style.toCss(
            paragraphStyle,
            styles?.fontFamily ?? kDefaultFontFamily,
            styles?.fontFamilyFallback ?? const [],
            scale.abs(),
          );
          textElement.createElement(
            'tspan',
            attributes: {
              'fill': color.toHexString(alpha: false),
              'fill-opacity': '${color.a / 255}',
              'style': css,
            },
            children: [XmlText(content)],
          );
        }
        if (spanEnd > range.end) break;
        spanStart = spanEnd;
        spanIndex++;
      }
    }
  }

  @override
  Future<void> onVisible(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    ui.Size size,
  ) async {
    if (_latexRunner.isDisposed) return;
    _latexLayoutPending = true;
    await _renderLatex(getParagraph(blocState.data), renderTransform);
  }

  @override
  Future<void> updateView(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    ui.Size size,
  ) async {
    if (_latexRunner.isDisposed) return;
    _clearLatex();
    await _renderLatex(getParagraph(blocState.data), renderTransform);
  }

  @override
  void onHidden(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    ui.Size size,
  ) {
    _latexLayoutPending = false;
    _clearLatex();
  }

  @override
  void dispose() {
    _latexRunner.dispose();
    if (context == null) _tp?.dispose();
    _tp = null;
    _disposeLatexImages(_renderedLatex);
  }

  void _clearLatex() {
    _latexRunner.cancel();
    _disposeLatexImages(_renderedLatex);
  }

  static void _disposeLatexImages(Map<int, (ui.Image, double)> images) {
    for (final (image, _) in images.values) {
      image.dispose();
    }
    images.clear();
  }

  InlineSpan? get span => _tp?.text;
}

class TextRenderer extends GenericTextRenderer<TextElement> {
  @override
  final TextContext? context;

  TextRenderer(super.element, [super.layer, this.context]);

  @override
  TextRenderer _transform({
    required Offset position,
    required double rotation,
    required double shear,
    double scaleX = 1,
    double scaleY = 1,
    // ignore: unused_element_parameter
    double strokeWidthFactor = 1,
  }) => TextRenderer(
    element.copyWith(
      position: position.toPoint(),
      rotation: rotation,
      shear: shear,
      scale: element.scale * max(scaleX, scaleY),
    ),
    layer,
    context,
  );

  @override
  text.TextParagraph getParagraph(NoteData document) => element.area.paragraph;
}
