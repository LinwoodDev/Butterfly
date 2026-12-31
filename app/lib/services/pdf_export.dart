part of 'batch_export.dart';

Future<ExportOutput> _buildVectorPdf(
  DocumentExportSource source,
  List<ExportItem> items,
  PdfExportMode mode,
  void Function(double)? onProgress,
) async {
  final state = source.state;
  final name = exportFileName(source, items, .pdf);
  final writer = VectorPdfWriter(state.data, state.assetService, mode);
  try {
    // Consecutive areas share the same renderer setup and loaded assets.
    var i = 0;
    while (i < items.length) {
      final pageId = items[i].page, page = source._page(pageId);
      // Filter the snapshot before building renderers. Older pages can have
      // elements without IDs and these must still respect layer visibility.
      final visible = page.copyWith(
        layers: [
          for (final layer in page.layers)
            if (!state.invisibleLayers.contains(layer.id)) layer,
        ],
      );
      final viewport = await source._viewport(visible);
      try {
        while (i < items.length && items[i].page == pageId) {
          final item = items[i];
          await writer.addPage(item.options, viewport, (group, options) async {
            final controller = source.bloc.editorController;
            final image = await controller.rendererCubit.renderImage(
              controller,
              state.data,
              visible,
              state.info,
              options,
              cameraViewport: CameraViewport.unbaked(
                backgrounds: options.renderBackground
                    ? viewport.backgrounds
                    : const [],
                unbakedElements: group,
              ),
              docState: source._renderState(item.page, visible),
            );
            if (image == null) {
              throw StateError('Could not render ${item.name}');
            }
            return image;
          });
          i++;
          onProgress?.call(i / items.length);
        }
      } finally {
        source._disposeViewport(viewport);
      }
    }
    return ExportOutput(
      await writer.encode(name),
      name,
      ExportFormat.pdf.mimeType,
      ExportFormat.pdf.uniformTypeIdentifier,
    );
  } finally {
    await writer.dispose();
  }
}

typedef PdfRasterizer = Future<Image> Function(
  List<Renderer<PadElement>>,
  ImageExportOptions options,
);

/// Owns the export documents. No page or annotation is edited on a document
/// shared with the viewport. Only this export's selected pages are assembled.
class VectorPdfWriter {
  VectorPdfWriter(this.document, this.assets, this.mode);
  final NoteData document;
  final AssetService assets;
  final PdfExportMode mode;
  final _sources = <String, PdfDocument>{};
  final _edited = <PdfElement, PdfDocument>{};
  late final _svgs = _PdfSvgAssets(document);
  final _sheets = <PdfDocument>[];

  Future<PdfPage> _source(PdfElement element) async {
    var pdf = _sources[element.source];
    if (pdf == null) {
      final bytes = await assets.computeDataFromSource(
        element.source,
        document,
      );
      if (bytes == null) throw StateError('Missing PDF source');
      pdf = await PdfDocument.openData(bytes);
      _sources[element.source] = pdf;
    }
    final page = pdf.pages[element.page];
    if (element.annotationChanges.isEmpty) return page;
    final edited = _edited[element] ??= await editedPdfPage(page, element);
    return edited.pages.single;
  }

  Future<void> dispose() async {
    await Future.wait(
      [
        ..._sheets,
        ..._edited.values,
        ..._sources.values,
      ].map((pdf) => pdf.dispose()),
    );
  }

  Future<Uint8List> encode(String name) async {
    if (_sheets.length == 1) return _sheets.single.encodePdf();
    final output = await PdfDocument.createNew(sourceName: name);
    try {
      output.pages = [for (final sheet in _sheets) sheet.pages.single];
      return await output.encodePdf();
    } finally {
      await output.dispose();
    }
  }

  Future<void> addPage(
    ExportOptions options,
    CameraViewport viewport,
    PdfRasterizer rasterize,
  ) async {
    final size = RendererCubit.exportSize(options);
    final camera = RendererCubit.exportTransform(options);
    final bounds = camera.localToGlobalRect(Offset.zero & size);
    final width = canvasUnitsToPdfPoints(size.width);
    final height = canvasUnitsToPdfPoints(size.height);
    final sheet = await PdfDocument.createNew(
      sourceName: 'page-${_sheets.length}.pdf',
    );
    _sheets.add(sheet);
    final elements = viewport.unbakedElements
        .where((r) => r.isVisible(bounds))
        .toList();
    final first = elements.firstOrNull;
    PdfPage? base;
    // Whole-page imports preserve the source objects, annotation appearances
    // and page boxes. Compare the rendered dimensions, not the import scale.
    if (first is PdfRenderer &&
        !first.element.invert &&
        first.rotation == 0 &&
        first.shear == 0 &&
        camera.rotation == 0 &&
        first.element.position.x == first.rect.left &&
        first.element.position.y == first.rect.top &&
        _sameRect(camera.globalToLocalRect(first.rect), Offset.zero & size)) {
      final page = await _source(first.element);
      if ((page.width - width).abs() < 0.001 &&
          (page.height - height).abs() < 0.001) {
        base = page;
      }
    }

    final k = kPdfPointsPerCanvasUnit;
    var toPage = PdfAffineTransform(k, 0, 0, -k, 0, height);
    if (base != null) {
      sheet.pages = [base];
      await sheet.assemble();
      final geometry = await sheet.pages.single.loadGeometry();
      toPage = geometry.toTopLeft.inverse().multiply(
        PdfAffineTransform.scale(k, k),
      );
      elements.removeAt(0);
    } else {
      await sheet.editor.addPage(width: width, height: height);
    }
    final transform = toPage
        .multiply(PdfAffineTransform.rotation(camera.rotation))
        .multiply(PdfAffineTransform.scale(camera.size, camera.size))
        .multiply(
          PdfAffineTransform.translation(
            -camera.position.dx,
            -camera.position.dy,
          ),
        );
    final painter = PdfVectorPainter(
      transform,
      SvgRenderContext(assets, camera, size),
      editableInk: mode == .ink,
    );
    final pixelScale = camera.size * options.toImageOptions().quality;
    final commands = <PdfObjectCommand>[];

    Future<void> raster(
      List<Renderer<PadElement>> group, {
      bool background = false,
    }) async {
      // Avoid allocating an entire page of transparent pixels around a
      // small fallback. Leave room for antialiasing and the blur kernel.
      final page = Offset.zero & size;
      Rect? region;
      for (final r in group) {
        final box = r.expandedRect;
        if (box == null) {
          region = page;
          break;
        }
        final blur = switch (r.element) {
          PenElement(:final property) => math.max(
            property.paint.blur,
            property.fillPaint.blur,
          ),
          ShapeElement(:final property) => math.max(
            property.paint.blur,
            property.shape.fillPaint.blur,
          ),
          PolygonElement(:final property) => math.max(
            property.paint.blur,
            property.fillPaint.blur,
          ),
          _ => 0.0,
        };
        final bounds = camera
            .globalToLocalRect(box)
            .inflate(2 + 4 * blur * camera.size * (1 + r.shear.abs()));
        region = region?.expandToInclude(bounds) ?? bounds;
      }
      final clip = (region ?? page).intersect(page);
      if (clip.isEmpty) return;
      final origin = camera.localToGlobal(clip.topLeft);
      final image = await rasterize(
        group,
        options.toImageOptions().copyWith(
          x: origin.dx,
          y: origin.dy,
          width: clip.width,
          height: clip.height,
          padding: const ExportPadding(),
          renderBackground: background,
        ),
      );
      commands.add(
        await _image(
          image,
          toPage.multiply(
            PdfAffineTransform(
              clip.width,
              0,
              0,
              -clip.height,
              clip.left,
              clip.bottom,
            ),
          ),
        ),
      );
    }

    if (base == null && options.renderBackground) {
      final background = <PdfObjectCommand>[];
      for (final r in viewport.backgrounds) {
        final paths = switch (r) {
          TextureBackgroundRenderer(texture: final PatternTexture texture) =>
            painter.pattern(texture, bounds.inflate(20), camera.size),
          SvgBackgroundRenderer() when camera.rotation == 0 =>
            painter.svgBackground(
              r.element,
              await _svgs.load(
                r.element.source,
                pixelScale * math.max(r.element.scaleX, r.element.scaleY),
              ),
              bounds,
            ),
          _ => null,
        };
        if (paths == null) {
          background.clear();
          await raster([], background: true);
          break;
        }
        background.addAll(paths);
      }
      commands.addAll(background);
    }

    // Reproduce ViewPainter's combine groups at their first paint position.
    // Transparent masks use Flutter's saveLayer and must be painted together.
    final groups = <String, List<Renderer<PadElement>>>{};
    for (final r in elements.whereType<CombinableRenderer<PadElement>>()) {
      if (r.combineId != null) (groups[r.combineId!] ??= []).add(r);
    }
    final pending = <Renderer<PadElement>>[];
    Future<void> flush() async {
      if (pending.isEmpty) return;
      await raster(List.of(pending));
      pending.clear();
    }

    bool complete(Renderer<PadElement> r) {
      final box = r.expandedRect;
      return box == null || _inside(camera.globalToLocalRect(box), size);
    }

    for (final r in elements) {
      if (r is CombinableRenderer<PadElement> && r.combineId != null) {
        final group = groups[r.combineId!]!;
        if (!identical(group.first, r)) continue;
        if (group.length > 1 &&
            group.any(
              (e) =>
                  e is! PenRenderer ||
                  !complete(e) ||
                  e.element.property.paint.previewColor.a != 255 ||
                  e.element.property.fillPaint.previewColor.a > 0,
            )) {
          pending.addAll(group);
          continue;
        }
        if (group.length > 1) {
          await flush();
          for (final member in group) {
            final paths = painter.draw(member, document);
            if (paths == null) {
              await raster([member]);
            } else {
              commands.addAll(paths);
            }
          }
          continue;
        }
      }
      // A PDF page boundary only hides drawing commands. Do not copy text,
      // image bytes or stroke data from outside the exported selection.
      if (!complete(r)) {
        pending.add(r);
        continue;
      }
      if (r is PdfRenderer && !r.element.invert) {
        await flush();
        final e = r.element, source = await _source(e);
        final data = e.annotationChanges.isEmpty
            ? await assets.computeDataFromSource(e.source, document)
            : await source.document.encodePdf();
        if (data == null) throw StateError('Missing PDF source');
        final placement = painter.placement(r, source);
        // PDFium renders imported paper on white, even over a grid.
        commands.add(
          PdfDrawPath(
            PdfVectorPath()..addRect(0, 0, source.width, source.height),
            fill: const PdfRgba(255, 255, 255),
            transform: placement,
          ),
        );
        commands.add(
          PdfPlacePage(
            data,
            pageIndex: source.pageNumber - 1,
            transform: placement,
          ),
        );
      } else if (r is ImageRenderer) {
        await flush();
        final image = await assets.getImage(r.element.source, document);
        if (image == null) throw StateError('Missing image source');
        commands.add(await _image(image, painter.imagePlacement(r)));
      } else {
        final paths = switch (r) {
          TextRenderer() => await painter.label(r, document),
          SvgRenderer() => painter.svg(r, await _svgs.element(r, pixelScale)),
          _ => painter.draw(r, document),
        };
        if (paths == null) {
          pending.add(r);
        } else {
          await flush();
          commands.addAll(paths);
        }
      }
    }
    await flush();
    await sheet.pages.single.addObjects(commands);
  }

  static bool _sameRect(Rect a, Rect b) =>
      (a.topLeft - b.topLeft).distance < 0.001 &&
      (a.bottomRight - b.bottomRight).distance < 0.001;

  static bool _inside(Rect r, Size size) =>
      r.left >= -0.001 &&
      r.top >= -0.001 &&
      r.right <= size.width + 0.001 &&
      r.bottom <= size.height + 0.001;

  static Future<PdfDrawImage> _image(
    Image image,
    PdfAffineTransform transform,
  ) async {
    try {
      final data = await image.toByteData(
        format: ImageByteFormat.rawStraightRgba,
      );
      if (data == null) throw StateError('Could not read PDF bitmap');
      return PdfDrawImage(
        Uint8List.sublistView(data),
        width: image.width,
        height: image.height,
        transform: transform,
      );
    } finally {
      image.dispose();
    }
  }
}
