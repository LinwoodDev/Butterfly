import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image/image.dart' as img;

Future<ByteData?> encodePng(
  ui.Image image, {
  Future<ByteData?> Function(ui.Image image)? imageToByteData,
}) async {
  final png =
      await (imageToByteData?.call(image) ??
          image.toByteData(format: ui.ImageByteFormat.png));
  return png == null ? null : _cropOversizedPng(png, image);
}

ByteData _cropOversizedPng(ByteData png, ui.Image image) {
  if (png.lengthInBytes < 24 ||
      (png.getUint32(16) <= image.width && png.getUint32(20) <= image.height)) {
    return png;
  }

  // Chromium can encode at the browser canvas size, leaving the requested
  // image in the top-left corner.
  final decoded = img.decodePng(Uint8List.sublistView(png));
  if (decoded == null ||
      decoded.width < image.width ||
      decoded.height < image.height) {
    return png;
  }
  return ByteData.sublistView(
    img.encodePng(
      img.copyCrop(
        decoded,
        x: 0,
        y: 0,
        width: image.width,
        height: image.height,
      ),
    ),
  );
}

img.Image Function(img.Image) updateImageBackground([
  img.ColorRgba8? background,
]) => (image) {
  if (image.numChannels != 4) return image;
  final imageBg = img.Image(width: image.width, height: image.height);
  img.fill(imageBg, color: background ?? img.ColorRgb8(255, 255, 255));
  return img.compositeImage(imageBg, image);
};

Future<img.Image> convertFlutterUiToImage(ui.Image uiImage) async {
  final uiBytes = await uiImage.toByteData();

  final image = img.Image.fromBytes(
    width: uiImage.width,
    height: uiImage.height,
    bytes: uiBytes!.buffer,
    numChannels: 4,
  );

  return image;
}

// ImageDescriptor.raw on web can decode through a browser ImageBitmap.
// Skwasm may still need the pixels after the PDF renderer releases its
// image, when a recorded preview is finally read back.
Future<ui.Image> decodeRasterPixels(
  Uint8List pixels,
  int width,
  int height,
  ui.PixelFormat format,
) {
  final result = Completer<ui.Image>();
  ui.decodeImageFromPixels(pixels, width, height, format, result.complete);
  return result.future;
}

Future<ui.Image> convertImageToFlutterUi(img.Image image) async {
  if (image.format != img.Format.uint8 || image.numChannels != 4) {
    final cmd = img.Command()
      ..image(image)
      ..convert(format: img.Format.uint8, numChannels: 4);
    final rgba8 = await cmd.getImageThread();
    if (rgba8 != null) {
      image = rgba8;
    }
  }

  if (kIsWeb) {
    return decodeRasterPixels(
      image.toUint8List(),
      image.width,
      image.height,
      ui.PixelFormat.rgba8888,
    );
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(image.toUint8List());
  try {
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      height: image.height,
      width: image.width,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    try {
      final codec = await descriptor.instantiateCodec(
        targetHeight: image.height,
        targetWidth: image.width,
      );
      try {
        return (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
    }
  } finally {
    buffer.dispose();
  }
}
