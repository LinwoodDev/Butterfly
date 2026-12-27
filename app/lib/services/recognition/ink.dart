import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:collection/collection.dart';
import 'package:lw_handwriting/lw_handwriting.dart';
import 'package:material_leap/material_leap.dart';

/// Selected ink in document coordinates, independent of the current viewport.
class InkSelection {
  final List<PenRenderer> strokes;
  late final Rect bounds = strokes.isEmpty ? Rect.zero : _bounds(strokes);
  late final List<InkLine> lines = [
    // A rotated selection has one angle shared by all its strokes. Group
    // before finding rows so adjacent upright writing stays independent.
    for (final group in strokes.groupListsBy((s) => s.rotation % 360).values)
      ..._groupLines(group),
  ];

  InkSelection(Iterable<Renderer<PenElement>> strokes)
    : strokes = List.unmodifiable(
        strokes
            .where((s) => s.element.points.isNotEmpty)
            .map((s) => s is PenRenderer ? s : PenRenderer(s.element, s.layer))
            .where((s) {
              final rect = s.expandedRect;
              return rect.isFinite && !rect.isEmpty && !s.rect.isEmpty;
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

// A rotation in Butterfly moves the stroke centers and rotates each path
// around its own center. Undo both in the same frame before grouping.
CameraTransform _writingFrame(PenRenderer first) => first.rotation == 0
    ? const CameraTransform()
    : CameraTransform(1, first.rect.center, 1, -first.rotation * pi / 180);

Rect _writingRect(CameraTransform frame, PenRenderer stroke) {
  if (frame.rotation == 0) return stroke.expandedRect;
  final rect = stroke.rect;
  return Rect.fromCenter(
    center: frame.globalToLocal(rect.center),
    width: rect.width + rect.height * stroke.shear.abs(),
    height: rect.height,
  );
}

class InkLine implements RecognitionLine {
  final List<PenRenderer> strokes;
  late final Rect bounds = _bounds(strokes);

  late final _frame = _writingFrame(strokes.first);

  /// Bounds in upright writing coordinates. [bounds] stays in document space.
  late final List<Rect> strokeBounds = [
    for (final stroke in strokes) _writingRect(_frame, stroke),
  ];
  late final Rect recognitionBounds = strokeBounds.reduce(
    (a, b) => a.expandToInclude(b),
  );

  /// Strokes in drawing order with a shared rotation, including late marks.
  InkLine.fromStrokes(Iterable<PenRenderer> strokes)
    : strokes = List.unmodifiable(strokes);

  @override
  Float32List sampleStrokes({
    required int pointsPerUnit,
    required int maxPoints,
  }) => sampleStrokeFeatures(
    [
      for (final stroke in strokes)
        [
          for (final p in stroke.element.points)
            _frame
                .globalToLocal(stroke.transformPoint(Offset(p.x, p.y)))
                .toPoint(),
        ],
    ],
    pointsPerUnit: pointsPerUnit,
    maxPoints: maxPoints,
  );

  /// Grayscale row-major pixels. Model alignment adds white space on the right.
  @override
  Future<({Uint8List pixels, int width})> rasterize({
    required int height,
    required int maxWidth,
    int widthMultiple = 1,
  }) async {
    final area = recognitionBounds.inflate(recognitionBounds.height * .06);
    final naturalWidth = area.width / area.height * height;
    final width = min(
      maxWidth,
      (naturalWidth / widthMultiple).ceil() * widthMultiple,
    );
    final rgba = await _render(
      strokes,
      area,
      width,
      height,
      .rawRgba,
      frame: _frame,
    );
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
  ImageByteFormat format, {
  CameraTransform frame = const CameraTransform(),
}) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawColor(const Color(0xffffffff), BlendMode.src);
  if (!area.isEmpty) {
    final scale = min(width / area.width, height / area.height);
    final camera = CameraTransform(1, frame.localToGlobal(area.topLeft));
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
    canvas.rotate(frame.rotation);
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

typedef _Stroke = ({PenRenderer pen, Rect rect, int index});

class _Row {
  final List<_Stroke> strokes = [];
  Rect body;

  _Row(_Stroke first) : body = first.rect {
    strokes.add(first);
  }

  void add(_Stroke stroke) {
    strokes.add(stroke);
    body = body.expandToInclude(stroke.rect);
  }
}

List<InkLine> _groupLines(List<PenRenderer> strokes) {
  final frame = _writingFrame(strokes.first);
  final ordered = [
    for (final (index, pen) in strokes.indexed)
      (pen: pen, rect: _writingRect(frame, pen), index: index),
  ]..sort((a, b) => a.rect.center.dy.compareTo(b.rect.center.dy));
  return [
    for (final row in _groupRows(ordered))
      InkLine.fromStrokes(
        (row.strokes..sort((a, b) => a.index.compareTo(b.index))).map(
          (s) => s.pen,
        ),
      ),
  ];
}

List<_Row> _groupRows(List<_Stroke> ordered) {
  final heights = ordered.map((s) => s.rect.height).toList()..sort();
  // Estimate letter height from the upper quartile so dots and crossbars
  // don't determine the spacing. Process these marks after the letter bodies.
  final letterHeight = heights[heights.length * 3 ~/ 4];
  final rows = <_Row>[];
  final marks = <_Stroke>[];
  for (final stroke in ordered) {
    final rect = stroke.rect;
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
  final smaller = <_Stroke>[];
  var index = 0;
  for (final mark in marks) {
    final center = mark.rect.center;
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
    if (distance(row) <= row.body.height * .65) {
      row.strokes.add(mark);
    } else {
      smaller.add(mark);
    }
  }
  // Small writing far from a heading may span several rows of its own.
  // Re-estimate its scale instead of treating every stroke as a diacritic.
  if (smaller.isNotEmpty) {
    rows.addAll(_groupRows(smaller));
    rows.sort((a, b) => a.body.center.dy.compareTo(b.body.center.dy));
  }
  return rows;
}
