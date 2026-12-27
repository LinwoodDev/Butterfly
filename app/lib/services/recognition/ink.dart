import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly_api/butterfly_api.dart';

/// Selected ink in document coordinates, independent of the current viewport.
class InkSelection {
  final List<PenRenderer> strokes;
  late final Rect bounds = strokes.isEmpty ? Rect.zero : _bounds(strokes);
  late final List<InkLine> lines = _groupLines(strokes);

  InkSelection(Iterable<Renderer<PenElement>> strokes)
    : strokes = List.unmodifiable(
        strokes
            .where((s) => s.element.points.isNotEmpty)
            .map((s) => s is PenRenderer ? s : PenRenderer(s.element, s.layer))
            .where((s) {
              final rect = s.expandedRect;
              return rect.isFinite && !rect.isEmpty;
            }),
      );

  Future<Uint8List> preview() async {
    if (strokes.isEmpty) return _render(strokes, bounds, 1, 1, .png);
    final area = bounds.inflate(bounds.shortestSide * .06);
    final scale = min(1024 / area.width, 512 / area.height);
    return _render(
      strokes,
      area,
      (area.width * scale).ceil(),
      (area.height * scale).ceil(),
      .png,
    );
  }
}

Rect _bounds(List<PenRenderer> strokes) => strokes
    .map((stroke) => stroke.expandedRect)
    .reduce((a, b) => a.expandToInclude(b));

class InkLine {
  final List<PenRenderer> strokes;
  late final Rect bounds = _bounds(strokes);

  /// The strokes must be in drawing order, including any late marks.
  InkLine.fromStrokes(Iterable<PenRenderer> strokes)
    : strokes = List.unmodifiable(strokes);

  /// Samples centerlines at even arc-length intervals. Each triple is the
  /// normalized displacement from the previous point and a pen-down flag.
  Float32List sampleStrokes({
    required int pointsPerUnit,
    required int maxPoints,
  }) {
    final paths = [
      for (final stroke in strokes)
        [
          for (final p in stroke.element.points)
            stroke.transformPoint(Offset(p.x, p.y)),
        ],
    ];
    // Measure the trajectory itself: pen thickness must not affect sampling.
    var extent = Rect.fromPoints(paths.first.first, paths.first.first);
    for (final path in paths) {
      for (final p in path) {
        extent = extent.expandToInclude(Rect.fromPoints(p, p));
      }
    }
    // A rotated horizontal stroke can retain a tiny nonzero vertical span.
    final unit = extent.height > extent.width * 1e-12
        ? extent.height
        : extent.width > 0
        ? extent.width
        : 1.0;
    final features = <double>[];
    var previous = paths.first.first;
    for (final path in paths) {
      final lengths = Float64List(path.length);
      for (var i = 1; i < path.length; i++) {
        lengths[i] = lengths[i - 1] + (path[i] - path[i - 1]).distance;
      }
      final intervals = lengths.last * pointsPerUnit / unit;
      if (!intervals.isFinite ||
          intervals > maxPoints - features.length ~/ 3 - 1) {
        throw const FormatException('Stroke sequence exceeds model limit');
      }
      final count = intervals.ceil();
      var end = 1;
      for (var i = 0; i <= count; i++) {
        var point = path.first;
        if (i == count) {
          point = path.last;
        } else if (i > 0) {
          final target = i * lengths.last / count;
          while (end < lengths.length - 1 && lengths[end] < target) {
            end++;
          }
          final start = lengths[end - 1];
          final fraction = (target - start) / (lengths[end] - start);
          point = path[end - 1] + (path[end] - path[end - 1]) * fraction;
        }
        final delta = (point - previous) / unit;
        features
          ..add(delta.dx)
          ..add(delta.dy)
          ..add(i == 0 ? 1 : 0);
        previous = point;
      }
    }
    return Float32List.fromList(features);
  }

  /// Grayscale row-major pixels. Model alignment adds white space on the right.
  Future<({Uint8List pixels, int width})> rasterize({
    required int height,
    required int maxWidth,
    int widthMultiple = 1,
  }) async {
    final area = bounds.inflate(bounds.height * .06);
    final naturalWidth = area.width / area.height * height;
    final width = min(
      maxWidth,
      (naturalWidth / widthMultiple).ceil() * widthMultiple,
    );
    final rgba = await _render(strokes, area, width, height, .rawRgba);
    final pixels = Uint8List(width * height);
    for (var i = 0; i < pixels.length; i++) {
      pixels[i] = rgba[i * 4];
    }
    return (pixels: pixels, width: width);
  }
}

Future<Uint8List> _render(
  List<PenRenderer> strokes,
  Rect area,
  int width,
  int height,
  ImageByteFormat format,
) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawColor(const Color(0xffffffff), BlendMode.src);
  if (!area.isEmpty) {
    final scale = min(width / area.width, height / area.height);
    final camera = CameraTransform(1, area.topLeft);
    final paint = Paint()..color = const Color(0xff000000);
    // A very tall selection can reduce pen strokes to fractions of a pixel.
    // Thicken the silhouette only for inference, leaving the preview intact.
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final minWidth = format == ImageByteFormat.rawRgba
        ? min(2.0, height / 32) / scale
        : 0.0;
    canvas.translate(0, (height - area.height * scale) / 2);
    canvas.scale(scale);
    for (final stroke in strokes) {
      canvas.save();
      stroke.transformCanvas(canvas, camera);
      stroke.paintSilhouette(canvas, paint);
      final extra = minWidth - stroke.element.property.strokeWidth;
      if (extra > 0) {
        outline.strokeWidth = extra;
        stroke.paintSilhouette(canvas, outline);
      }
      canvas.restore();
    }
  }
  final picture = recorder.endRecording();
  Image? image;
  try {
    image = await picture.toImage(width, height);
    final data = await image.toByteData(format: format);
    if (data == null) throw StateError('Failed to rasterize selection');
    return Uint8List.sublistView(data);
  } finally {
    image?.dispose();
    picture.dispose();
  }
}

class _Row {
  final List<PenRenderer> strokes = [];
  Rect body;

  _Row(PenRenderer first) : body = first.expandedRect {
    strokes.add(first);
  }

  void add(PenRenderer stroke) {
    strokes.add(stroke);
    body = body.expandToInclude(stroke.expandedRect);
  }
}

List<InkLine> _groupLines(List<PenRenderer> strokes) {
  if (strokes.isEmpty) return [];
  final heights = strokes.map((s) => s.expandedRect.height).toList()..sort();
  // Estimate letter height from the upper quartile so dots and crossbars
  // don't determine the spacing. Process these marks after the letter bodies.
  final letterHeight = heights[heights.length * 3 ~/ 4];
  final ordered = [...strokes]
    ..sort(
      (a, b) => a.expandedRect.center.dy.compareTo(b.expandedRect.center.dy),
    );
  final rows = <_Row>[];
  final marks = <PenRenderer>[];
  for (final stroke in ordered) {
    final rect = stroke.expandedRect;
    if (rect.height < letterHeight * .4) {
      marks.add(stroke);
      continue;
    }
    final row = rows.lastOrNull;
    if (row != null &&
        rect.center.dy - row.body.center.dy <=
            max(row.body.height, rect.height) * .55) {
      row.add(stroke);
    } else {
      rows.add(_Row(stroke));
    }
  }

  // Marks and rows are in vertical order. Do not expand a row's comparison
  // bounds as we attach marks, or one umlaut can pull in the next line.
  var index = 0;
  for (final mark in marks) {
    final center = mark.expandedRect.center;
    while (index + 1 < rows.length &&
        rows[index + 1].body.center.dy < center.dy) {
      index++;
    }
    double distance(_Row row) {
      final rect = row.body;
      final dx = max(0.0, (center.dx - rect.center.dx).abs() - rect.width / 2);
      final dy = max(0.0, (center.dy - rect.center.dy).abs() - rect.height / 2);
      return dy + min(dx, letterHeight * .25);
    }

    final next = index + 1 < rows.length ? rows[index + 1] : null;
    final row = next != null && distance(next) < distance(rows[index])
        ? next
        : rows[index];
    row.strokes.add(mark);
  }
  // The model receives pen movements in drawing order, including late marks.
  final order = {for (final (i, stroke) in strokes.indexed) stroke: i};
  return [
    for (final row in rows)
      InkLine.fromStrokes(
        row.strokes..sort((a, b) => order[a]!.compareTo(order[b]!)),
      ),
  ];
}
