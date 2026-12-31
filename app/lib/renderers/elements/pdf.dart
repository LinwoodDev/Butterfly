part of '../renderer.dart';

/// A navigation target only. The PDF owns the text and anchor.
class PdfCommentWaypoint extends Waypoint {
  final PdfElement pdf;
  final String key;
  PdfCommentWaypoint(this.pdf, this.key, String text, Point<double> position)
    : super(text, position);
}

class PdfRenderer extends Renderer<PdfElement> {
  static const _maxDimension = 2048.0;
  final AsyncResource<({ui.Image image, double? scale})> _image;
  bool _loadFailed = false;
  ui.Image? get image => _image.value?.image;
  double? get renderedScale => _image.value?.scale;
  bool get ownsImage => _image.ownsValue;

  PdfRenderer(
    super.element, [
    super.layer,
    ui.Image? image,
    double? renderedScale,
    bool ownsImage = true,
  ]) : _image = AsyncResource(
         disposeValue: (value) => value.image.dispose(),
         value: image == null ? null : (image: image, scale: renderedScale),
         ownsValue: ownsImage,
       );

  // Invalidate with the original document. Never cache edits or placement.
  static final _comments = Expando<Map<int, Future<PdfAnnotations>>>();

  factory PdfRenderer.forPlacement(PdfElement element, List<Area> areas) {
    final renderer = PdfRenderer(element);
    if (element.constraints case DynamicElementConstraints(includeArea: true)) {
      renderer.area = areas.firstWhereOrNull(
        (a) => a.rect.overlaps(renderer.rect),
      );
    }
    return renderer;
  }

  static Future<List<PdfCommentWaypoint>> commentWaypoints(
    NoteData document,
    AssetService assets,
    Iterable<PdfElement> elements,
    List<Area> areas,
  ) async {
    final results = <PdfCommentWaypoint>[];
    for (final element in elements) {
      final pdf = await assets.getPdfDocument(element.source, document);
      final page = pdf?.pages.elementAtOrNull(element.page);
      if (page == null || pdf == null) continue;
      final cache = _comments[pdf] ??= {};
      try {
        final notes = await (cache[element.page] ??= PdfAnnotations.read(
          page,
          commentsOnly: true,
        ));
        final renderer = PdfRenderer.forPlacement(element, areas);
        final size = renderer._signedSize;
        for (final mark in notes.marks(
          element.annotationChanges,
          commentsOnly: true,
        )) {
          final text = mark.spec.content.trim();
          if (text.isEmpty) continue;
          final p = notes.bounds(mark).center;
          final point = renderer.transformPoint(
            element.position.toOffset() +
                Offset(
                  p.dx * size.dx / notes.geometry.width,
                  p.dy * size.dy / notes.geometry.height,
                ),
          );
          results.add(
            PdfCommentWaypoint(element, mark.key, text, point.toPoint()),
          );
        }
      } catch (e, trace) {
        cache.remove(element.page);
        talker.error('Could not read PDF comments', e, trace);
      }
    }
    return results;
  }

  @override
  ContextMenuItem? getContextMenuItem(
    DocumentBloc bloc,
    BuildContext context,
  ) => element.id == null || bloc.embedding?.editable == false
      ? null
      : ContextMenuItem(
          icon: const PhosphorIcon(PhosphorIconsLight.filePdf),
          label: AppLocalizations.of(context).editPdfPage,
          onPressed: () {
            Navigator.of(context).pop(true);
            editPdfPage(context, bloc, element);
          },
        );

  Offset _relativePosition(Offset world) =>
      _inverseTransformPoint(world, rect.center, rotation * pi / 180, shear) -
      element.position.toOffset();

  bool containsCanvasPoint(Offset world) =>
      !rect.isEmpty &&
      Rect.fromPoints(
        Offset.zero,
        _signedSize,
      ).contains(_relativePosition(world));

  Offset pagePoint(Offset world, PdfPageGeometry geometry) {
    final p = _relativePosition(world);
    final size = _signedSize;
    return Offset(
      p.dx * geometry.width / size.dx,
      p.dy * geometry.height / size.dy,
    );
  }

  void transformPageCanvas(Canvas canvas, PdfPageGeometry geometry) {
    final size = _signedSize;
    canvas.translate(element.position.x, element.position.y);
    canvas.scale(size.dx / geometry.width, size.dy / geometry.height);
  }

  Offset get _signedSize {
    final constraints = element.constraints;
    var width = element.width;
    var height = element.height;
    if (constraints is ScaledElementConstraints) {
      width *= constraints.scaleX == 0 ? 1 : constraints.scaleX;
      height *= constraints.scaleY == 0 ? 1 : constraints.scaleY;
    } else if (constraints is FixedElementConstraints) {
      width = constraints.width == 0 ? width : constraints.width;
      height = constraints.height == 0 ? height : constraints.height;
    } else if (constraints is DynamicElementConstraints) {
      width = constraints.width;
      height = constraints.height;
      final ratio = constraints.aspectRatio;
      if (ratio != 0) {
        if (width == 0) width = height * ratio;
        if (height == 0) height = width / ratio;
      }
      if (constraints.includeArea) {
        final areaRect = area?.rect;
        if (areaRect == null) {
          width = element.width;
          height = element.height;
        } else {
          final right = element.position.x + element.width;
          final areaWidth = min(areaRect.right, right) - element.position.x;
          width = areaWidth == 0 ? element.width : areaWidth;
          final bottom = element.position.y + element.height;
          final areaHeight = min(areaRect.bottom, bottom) - element.position.y;
          height = areaHeight == 0 ? element.height : areaHeight;
        }
      }
      if (width == 0) width = element.width;
      if (height == 0) height = element.height;
    }
    return Offset(width, height);
  }

  @override
  bool onAssetUpdate(
    NoteData document,
    AssetService assetService,
    DocumentPage page,
    String path,
  ) {
    final uri = Uri.tryParse(element.source);
    if (uri != null && uri.hasScheme && !uri.isScheme('file')) return false;
    final sourcePath = uri?.path ?? element.source;
    final shouldUpdate = sourcePath == path;
    return shouldUpdate;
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
    final image = this.image;

    if (image == null) {
      // Match PDFium's paper while the first raster is loading. A gray
      // placeholder would flash across the canvas on every page switch.
      final paper = element.invert ? Colors.black : Colors.white;
      final placeholder = _loadFailed ? Colors.grey : paper;
      final color = element.background.a > 0
          ? element.background.toColor()
          : placeholder;
      canvas.drawRect(rect, Paint()..color = color);
    } else {
      _drawImage(canvas, image);
    }
  }

  void _drawImage(Canvas canvas, ui.Image image) {
    final paint = Paint()
      ..filterQuality = FilterQuality.high
      ..isAntiAlias = true;
    final signedSize = _signedSize;
    canvas.save();
    canvas.translate(element.position.x, element.position.y);
    canvas.scale(signedSize.dx < 0 ? -1 : 1, signedSize.dy < 0 ? -1 : 1);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(0, 0, signedSize.dx.abs(), signedSize.dy.abs()),
      paint,
    );
    canvas.restore();
  }

  @override
  Future<void> buildSvg(
    XmlDocument xml,
    NoteData document,
    DocumentPage page,
    Rect viewportRect,
    SvgRenderContext export,
  ) async {
    final bounds = rect.intersect(viewportRect);
    if (bounds.isEmpty) return;
    // Never embed the source PDF. It can contain other pages and metadata.
    final image = await _renderSvgCrop(document, export, bounds);
    try {
      final png = await encodePng(image);
      if (png == null) {
        throw StateError('Could not encode PDF page for SVG export.');
      }
      addSvgImage(
        xml,
        bounds,
        Uri.dataFromBytes(
          png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
          mimeType: 'image/png',
        ).toString(),
        // The raster includes mirroring. Map fractional bounds exactly.
        flipX: false,
        flipY: false,
        preserveAspectRatio: false,
      );
    } finally {
      image.dispose();
    }
  }

  Future<ui.Image> _renderSvgCrop(
    NoteData document,
    SvgRenderContext export,
    Rect bounds,
  ) async {
    // An offscreen page can have no cached raster. Use a private renderer so
    // disposing a live layer during export cannot invalidate the raster.
    final copy = PdfRenderer(element)..area = area;
    try {
      await copy._renderImage(
        export.assets,
        document,
        max(1.0, export.transform.size),
      );
      final raster = copy.image;
      if (raster == null) {
        throw StateError(
          'Could not render PDF page ${element.page + 1} for SVG export.',
        );
      }
      final scale = min(
        export.transform.size,
        _maxDimension / bounds.longestSide,
      );
      final width = (bounds.width * scale).ceil();
      final height = (bounds.height * scale).ceil();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..scale(width / bounds.width, height / bounds.height)
        ..translate(-bounds.left, -bounds.top);
      // A rotated crop has corners outside the visible region. Remove their
      // pixels before encoding, since an SVG clip alone leaves them readable.
      if (rotation != 0 || shear != 0 || export.transform.rotation != 0) {
        final corners = (Offset.zero & export.size)
            .toPolygon()
            .map(
              (corner) => _inverseTransformPoint(
                export.transform.localToGlobal(corner),
                rect.center,
                rotation * pi / 180,
                shear,
              ),
            )
            .toList();
        canvas.clipPath(Path()..addPolygon(corners, true));
      }
      copy._drawImage(canvas, raster);
      final picture = recorder.endRecording();
      try {
        return await picture.toImage(width, height);
      } finally {
        picture.dispose();
      }
    } finally {
      copy.dispose();
    }
  }

  @override
  void onHidden(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    ui.Size size,
  ) {
    _image.clear();
  }

  @override
  Future<void> onVisible(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    ui.Size size,
  ) async {
    return _renderImage(
      blocState.assetService,
      blocState.data,
      renderTransform.size * renderTransform.pixelRatio,
    );
  }

  @override
  Future<void> updateView(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    ui.Size size,
  ) async {
    final scale = renderTransform.size * renderTransform.pixelRatio;
    if (renderedScale != null && (renderedScale! - scale).abs() < 0.001) {
      return;
    }
    return _renderImage(blocState.assetService, blocState.data, scale);
  }

  Future<void> _renderImage(
    AssetService assetService,
    NoteData document,
    double scale,
  ) async {
    if (image != null &&
        renderedScale != null &&
        (renderedScale! - scale).abs() < 0.001) {
      return;
    }

    await _image.load(
      (task) async {
        _loadFailed = false;
        final data = await assetService.getPdfDocument(
          element.source,
          document,
        );
        if (task.isCanceled) return null;
        if (data == null) {
          _loadFailed = true;
          return null;
        }

        var renderScale = scale;
        final renderRect = rect;
        if (renderRect.isEmpty ||
            !renderRect.isFinite ||
            scale <= 0 ||
            !scale.isFinite) {
          return null;
        }
        if (renderRect.width * renderScale > _maxDimension) {
          renderScale = _maxDimension / renderRect.width;
        }
        if (renderRect.height * renderScale > _maxDimension) {
          renderScale = _maxDimension / renderRect.height;
        }

        // A narrow page can be smaller than one pixel after downscaling.
        final width = max(1, (renderRect.width * renderScale).toInt());
        final height = max(1, (renderRect.height * renderScale).toInt());

        final page = data.pages.elementAtOrNull(element.page);
        final copy = page != null && element.annotationChanges.isNotEmpty
            ? await editedPdfPage(page, element)
            : null;
        final PdfImage? raster;
        try {
          raster = await (copy?.pages.single ?? page)?.render(
            x: 0,
            y: 0,
            width: width,
            height: height,
            fullWidth: width.toDouble(),
            fullHeight: height.toDouble(),
          );
        } finally {
          await copy?.dispose();
        }
        if (raster == null) {
          if (!task.isCanceled) _loadFailed = true;
          return null;
        }
        late ui.Image uiImage;
        img.Image? imageToInvert;
        try {
          if (task.isCanceled) return null;
          if (element.invert) {
            imageToInvert = raster.createImageNF();
          } else if (kIsWeb) {
            uiImage = await decodeRasterPixels(
              raster.pixels,
              raster.width,
              raster.height,
              ui.PixelFormat.bgra8888,
            );
          } else {
            uiImage = await raster.createImage();
          }
        } finally {
          raster.dispose();
        }
        if (imageToInvert != null) {
          final cmd = img.Command()
            ..image(imageToInvert)
            ..invert();
          final converted = await cmd.getImage();
          if (task.isCanceled) return null;
          uiImage = await convertImageToFlutterUi(converted ?? imageToInvert);
        }
        return (image: uiImage, scale: scale);
      },
      onError: (error, stackTrace) {
        _loadFailed = true;
        talker.error(
          'Failed to render PDF element ${element.source}',
          error,
          stackTrace,
        );
        _image.clear();
      },
    );
  }

  @override
  Rect get rect {
    final position = element.position.toOffset();
    return Rect.fromPoints(position, position + _signedSize);
  }

  @override
  PdfRenderer _transform({
    required Offset position,
    required double rotation,
    required double shear,
    double scaleX = 1,
    double scaleY = 1,
    // ignore: unused_element_parameter
    double strokeWidthFactor = 1,
  }) {
    return PdfRenderer(
      element.copyWith(
        position: transformAssetPosition(
          element.position,
          rect,
          position,
          scaleX,
          scaleY,
        ),
        rotation: rotation,
        shear: shear,
        constraints: element.constraints.scale(scaleX, scaleY),
      ),
      layer,
      image,
      renderedScale,
      false,
    );
  }

  @override
  void dispose() {
    _image.dispose();
  }
}
