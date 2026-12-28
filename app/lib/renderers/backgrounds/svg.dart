part of '../renderer.dart';

class SvgBackgroundRenderer extends Renderer<SvgBackground> {
  final _picture = AsyncResource<PictureInfo>(
    disposeValue: (info) => info.picture.dispose(),
  );
  PictureInfo? get _pictureInfo => _picture.value;
  ui.Image? _tile;

  SvgBackgroundRenderer(super.element);

  @override
  Future<void> setup(
    TransformCubit transformCubit,
    NoteData document,
    AssetService assetService,
    DocumentPage page,
  ) async {
    super.setup(transformCubit, document, assetService, page);
    final bytes = getDataFromSource(document, element.source);
    if (bytes == null) return;
    await _picture.load(
      (_) => vg.loadPicture(SvgStringLoader(normalizeSvgBytes(bytes)), null),
    );
    _tile?.dispose();
    _tile = null;
  }

  @override
  void dispose() {
    _tile?.dispose();
    _tile = null;
    _picture.dispose();
  }

  // Cache one tile per resolution instead of rasterizing every zoom frame.
  ui.Image _rasterTile(ui.Picture picture, Size pixels) {
    int resolution(double length) => 1 << (length.ceil() - 1).bitLength;
    final width = resolution(pixels.width);
    final height = resolution(pixels.height);
    if (_tile?.width != width || _tile?.height != height) {
      final recorder = ui.PictureRecorder();
      Canvas(recorder)
        ..scale(width / element.width, height / element.height)
        ..drawPicture(picture);
      final scaled = recorder.endRecording();
      _tile?.dispose();
      _tile = scaled.toImageSync(width, height);
      scaled.dispose();
    }
    return _tile!;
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
    final picture = _pictureInfo?.picture;
    if (picture == null) return;
    final tile = Size(
      element.width * element.scaleX,
      element.height * element.scaleY,
    );
    if (tile.isEmpty) return;
    final viewport = transform.localToGlobalRect(Offset.zero & size);
    final pixels = tile * (transform.size * transform.pixelRatio);
    if (pixels.width < size.width && pixels.height < size.height) {
      _drawTiles(canvas, _rasterTile(picture, pixels), tile, viewport);
      return;
    }
    // Keep large tiles vector-sharp. Skip subpixel strips.
    if (pixels.shortestSide < 1) return;
    final offsetX = -(viewport.left % tile.width);
    final offsetY = -(viewport.top % tile.height);
    for (var x = offsetX; x < viewport.width; x += tile.width) {
      for (var y = offsetY; y < viewport.height; y += tile.height) {
        canvas.save();
        canvas.translate(viewport.left + x, viewport.top + y);
        canvas.scale(element.scaleX, element.scaleY);
        canvas.drawPicture(picture);
        canvas.restore();
      }
    }
  }

  @override
  void buildSvg(
    XmlDocument xml,
    NoteData document,
    DocumentPage page,
    ui.Rect viewportRect,
    SvgRenderContext export,
  ) {
    final height = element.height;
    final width = element.width;
    final patternHeight = height * element.scaleY;
    final patternWidth = width * element.scaleX;
    if (patternWidth <= 0 || patternHeight <= 0) return;
    final id = createUniqueId();
    // Add pattern
    final pattern = xml
        .getOrCreateElement('svg')
        .getOrCreateElement('defs')
        .createElement(
          'pattern',
          attributes: {
            'id': 'svg-background-$id',
            'viewBox': '0,0,$width,$height',
            'width': '$patternWidth',
            'height': '$patternHeight',
            'patternUnits': 'userSpaceOnUse',
          },
        );
    final data = getUriDataFromSource(
      document,
      element.source,
      'image/svg+xml',
    ).toString();
    pattern.createElement(
      'image',
      attributes: {'xlink:href': data, 'width': '$width', 'height': '$height'},
    );
    // Add pattern to svg
    xml
        .getOrCreateElement('svg')
        .createElement(
          'rect',
          attributes: {
            'x': viewportRect.left.toString(),
            'y': viewportRect.top.toString(),
            'width': viewportRect.width.toString(),
            'height': viewportRect.height.toString(),
            'fill': 'url(#svg-background-$id)',
          },
        );
  }
}
