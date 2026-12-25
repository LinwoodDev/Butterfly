import 'dart:ui';

import 'package:butterfly/helpers/xml.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_leap/material_leap.dart';
import 'package:xml/xml.dart';

part 'pattern.dart';

void drawSurfaceTextureOnCanvas(
  SurfaceTexture texture,
  Canvas canvas,
  double scale,
  Offset offset,
  Size size, [
  Offset translation = .zero,
]) => switch (texture) {
  PatternTexture e => drawPatternTextureOnCanvas(
    e,
    canvas,
    scale,
    offset,
    size,
    translation,
  ),
};

void drawSurfaceTextureOnSvg(
  SurfaceTexture texture,
  XmlDocument xml,
  double scale,
  Offset offset,
  Size size, [
  Offset translation = .zero,
]) => switch (texture) {
  PatternTexture e => drawPatternTextureOnSvg(
    e,
    xml,
    scale,
    offset,
    size,
    translation,
  ),
};
