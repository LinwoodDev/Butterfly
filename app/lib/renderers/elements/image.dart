part of '../renderer.dart';

class ImageRenderer extends Renderer<ImageElement> {
  final AsyncResource<({ui.Image image, int? dimension})> _image;
  ui.Image? get image => _image.value?.image;
  bool get ownsImage => _image.ownsValue;

  ImageRenderer(
    super.element, [
    super.layer,
    ui.Image? image,
    bool ownsImage = true,
    int? dimension,
  ]) : _image = AsyncResource(
         disposeValue: (value) => value.image.dispose(),
         value: image == null ? null : (image: image, dimension: dimension),
         ownsValue: ownsImage,
       );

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
          width = areaWidth <= 0 ? element.width : areaWidth;
          final bottom = element.position.y + element.height;
          final areaHeight = min(areaRect.bottom, bottom) - element.position.y;
          height = areaHeight <= 0 ? element.height : areaHeight;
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
    if (shouldUpdate) {
      _image.clear();
    }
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
    if (image == null) {
      // Render placeholder
      final paint = Paint()
        ..color = Colors.grey
        ..style = PaintingStyle.fill;
      canvas.drawRect(rect, paint);
      return;
    }
    var paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..isAntiAlias = true;

    final signedSize = _signedSize;
    canvas.save();
    canvas.translate(element.position.x, element.position.y);
    canvas.scale(signedSize.dx < 0 ? -1 : 1, signedSize.dy < 0 ? -1 : 1);
    canvas.drawImageRect(
      image!,
      Rect.fromLTWH(0, 0, image!.width.toDouble(), image!.height.toDouble()),
      Rect.fromLTWH(0, 0, signedSize.dx.abs(), signedSize.dy.abs()),
      paint,
    );
    canvas.restore();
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
    if (!bounds.overlaps(viewportRect)) return;
    final signedSize = _signedSize;
    addSvgImage(
      xml,
      bounds,
      element.getUriData(document, 'image/png').toString(),
      flipX: signedSize.dx < 0,
      flipY: signedSize.dy < 0,
    );
  }

  @override
  Future<void> onVisible(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    ui.Size size,
  ) => updateView(editorController, blocState, renderTransform, size);

  @override
  Future<void> updateView(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    ui.Size size,
  ) {
    final original = max(element.width, element.height);
    final bounds = rect;
    final scale =
        max(bounds.width / element.width, bounds.height / element.height) *
        renderTransform.size *
        renderTransform.pixelRatio;
    // Bucket zoom levels to avoid decoding on every small change in scale.
    int? dimension;
    if (scale.isFinite && scale > 0 && scale < 1 && original.isFinite) {
      final target = max(1, (original * scale).ceil());
      final bucket = 1 << (target - 1).bitLength;
      if (bucket > 0 && bucket < original) dimension = bucket;
    }
    return _load(blocState, dimension);
  }

  @override
  Future<void> prepareForExport(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    ui.Size size, {
    required bool initialized,
  }) => _load(blocState, null);

  Future<void> _load(DocumentLoaded state, int? dimension) async {
    if (image != null && _image.value?.dimension == dimension) return;
    try {
      await _image.load((_) async {
        final loaded = dimension == null
            ? await state.assetService.getImage(element.source, state.data)
            : await state.assetService.getImage(
                element.source,
                state.data,
                maxDimension: dimension,
              );
        return loaded == null ? null : (image: loaded, dimension: dimension);
      });
    } catch (error, stack) {
      talker.warning('Failed to decode image', error, stack);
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
  Rect get rect {
    final position = element.position.toOffset();
    return Rect.fromPoints(position, position + _signedSize);
  }

  @override
  ImageRenderer _transform({
    required Offset position,
    required double rotation,
    required double shear,
    double scaleX = 1,
    double scaleY = 1,
    // ignore: unused_element_parameter
    double strokeWidthFactor = 1,
  }) {
    return ImageRenderer(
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
      false,
      _image.value?.dimension,
    );
  }

  @override
  void dispose() {
    _image.dispose();
  }

  @override
  Map<RendererOperation, RendererOperationCallback> getOperations() {
    Future<void> updateImage(
      DocumentBloc bloc,
      void Function(img.Command) update,
    ) async {
      final asset = Uri.tryParse(element.source);
      if (asset == null ||
          (!asset.isScheme('file') && asset.scheme.isNotEmpty) ||
          image == null) {
        return;
      }
      final state = bloc.state;
      if (state is! DocumentLoaded) return;
      final original = await state.assetService.getImage(
        element.source,
        state.data,
      );
      if (original == null) return;
      final img.Image imgImage;
      try {
        imgImage = await convertFlutterUiToImage(original);
      } finally {
        original.dispose();
      }
      var cmd = img.Command()..image(imgImage);
      update(cmd);
      cmd.encodePng();
      final converted = await cmd.getBytesThread();
      if (converted == null) return;
      bloc.add(AssetUpdated(asset.path, converted));
    }

    return {
      .invert: (bloc, context) => updateImage(bloc, (cmd) => cmd.invert()),
      .background: (bloc, context) =>
          updateImage(bloc, (cmd) => cmd.filter(updateImageBackground())),
      .grayscale: (bloc, context) =>
          updateImage(bloc, (cmd) => cmd.grayscale()),
    };
  }
}
