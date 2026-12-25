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
