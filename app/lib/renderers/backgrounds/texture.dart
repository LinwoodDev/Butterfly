part of '../renderer.dart';

class TextureBackgroundRenderer extends Renderer<TextureBackground> {
  TextureBackgroundRenderer(super.element);

  SurfaceTexture get texture => element.texture;

  @override
  Offset paintOrigin(CameraTransform transform) => transform.position;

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
    final viewport = transform.localToGlobalRect(
      (Offset.zero & size).inflate(20),
    );

    drawSurfaceTextureOnCanvas(
      texture,
      canvas,
      transform.size,
      viewport.topLeft,
      viewport.size,
      viewport.topLeft - transform.position,
    );
  }

  @override
  void buildSvg(
    XmlDocument xml,
    NoteData document,
    DocumentPage page,
    Rect viewportRect, {
    double zoom = 1,
  }) => drawSurfaceTextureOnSvg(
    texture,
    xml,
    zoom,
    viewportRect.topLeft,
    viewportRect.size,
    viewportRect.topLeft,
  );
}
