part of '../renderer.dart';

// Let the GPU repeat a single tile even when the viewport covers billions.
void _drawTiles(Canvas canvas, ui.Image image, Size tile, Rect viewport) {
  final shader = ui.ImageShader(
    image,
    TileMode.repeated,
    TileMode.repeated,
    Matrix4.diagonal3Values(
      tile.width / image.width,
      tile.height / image.height,
      1,
    ).storage,
    filterQuality: FilterQuality.medium,
  );
  canvas.drawRect(viewport, Paint()..shader = shader);
  shader.dispose();
}

void _addSvgTiles(XmlDocument xml, UriData? data, Size tile, Rect viewport) {
  if (data == null || tile.isEmpty) return;
  final svg = xml.getOrCreateElement('svg');
  final id = 'background-${createUniqueId()}';
  final dimensions = {'width': '${tile.width}', 'height': '${tile.height}'};
  final pattern = svg
      .getOrCreateElement('defs')
      .createElement(
        'pattern',
        attributes: {'id': id, 'patternUnits': 'userSpaceOnUse', ...dimensions},
      );
  pattern.createElement(
    'image',
    attributes: {
      'xlink:href': data.toString(),
      'preserveAspectRatio': 'none',
      ...dimensions,
    },
  );
  svg.createElement(
    'rect',
    attributes: {
      'x': '${viewport.left}',
      'y': '${viewport.top}',
      'width': '${viewport.width}',
      'height': '${viewport.height}',
      'fill': 'url(#$id)',
    },
  );
}
