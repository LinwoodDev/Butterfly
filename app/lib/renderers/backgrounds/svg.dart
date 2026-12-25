part of '../renderer.dart';

class SvgBackgroundRenderer extends Renderer<SvgBackground> {
  final _picture = AsyncResource<PictureInfo>(
    disposeValue: (info) => info.picture.dispose(),
  );
  PictureInfo? get _pictureInfo => _picture.value;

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
  }

  @override
  void dispose() {
    _picture.dispose();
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
    if (_pictureInfo == null) return;
    final sizeX = element.width * element.scaleX;
    final sizeY = element.height * element.scaleY;
    if (sizeX <= 0 || sizeY <= 0) return;
    final viewport = transform.localToGlobalRect(Offset.zero & size);
    if (transform.size < kMinZoom && _tooManyTiles(viewport, sizeX, sizeY)) {
      return;
    }
    final offsetX = (viewport.left / sizeX).floor() * sizeX;
    final offsetY = (viewport.top / sizeY).floor() * sizeY;
    for (var x = offsetX; x < viewport.right; x += sizeX) {
      for (var y = offsetY; y < viewport.bottom; y += sizeY) {
        canvas.save();
        canvas.translate(x, y);
        canvas.scale(element.scaleX, element.scaleY);
        canvas.drawPicture(_pictureInfo!.picture);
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
