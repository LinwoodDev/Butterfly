part of '../renderer.dart';

class TextureRenderer extends Renderer<TextureElement> {
  @override
  Rect get rect => Rect.fromPoints(
    element.firstPosition.toOffset(),
    element.secondPosition.toOffset(),
  );

  TextureRenderer(super.element, [super.layer]);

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
    final bounds = rect;
    final viewport = localViewport(
      transform.localToGlobalRect(Offset.zero & size),
    );
    final visible = bounds.intersect(viewport);
    if (visible.isEmpty) return;
    drawSurfaceTextureOnCanvas(
      element.texture,
      canvas,
      transform.size,
      visible.topLeft - bounds.topLeft,
      visible.size,
      visible.topLeft - transform.position,
    );
  }

  @override
  void buildSvg(
    XmlDocument xml,
    NoteData document,
    DocumentPage page,
    Rect viewportRect,
    SvgRenderContext export,
  ) {
    final bounds = rect;
    final visible = bounds.intersect(viewportRect);
    if (visible.isEmpty) return;
    drawSurfaceTextureOnSvg(
      element.texture,
      xml,
      export.transform.size,
      visible.topLeft - bounds.topLeft,
      visible.size,
      visible.topLeft,
    );
  }

  @override
  TextureRenderer _transform({
    required Offset position,
    required double rotation,
    required double shear,
    double scaleX = 1,
    double scaleY = 1,
    // ignore: unused_element_parameter
    double strokeWidthFactor = 1,
  }) {
    final sizeX =
        (element.firstPosition.x - element.secondPosition.x).abs() * scaleX;
    final sizeY =
        (element.firstPosition.y - element.secondPosition.y).abs() * scaleY;
    return TextureRenderer(
      element.copyWith(
        shear: shear,
        firstPosition: position.toPoint(),
        secondPosition: position.translate(sizeX, sizeY).toPoint(),
        rotation: rotation,
      ),
      super.layer,
    );
  }
}
