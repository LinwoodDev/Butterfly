import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:crypto/crypto.dart';

import 'ink.dart';

class SearchInkLine {
  final InkLine ink;
  final String _profile;
  Rect get bounds => ink.bounds;
  late final List<String> elementIds = [
    for (final stroke in ink.strokes) ?stroke.element.id,
  ];
  late final String hash = _fingerprint(ink, _profile);

  SearchInkLine._(this.ink, this._profile);
}

/// Keep overlapping layers independent. Drawing order is local to each layer.
Iterable<SearchInkLine> searchInkLines(
  DocumentPage page,
  String profile, {
  Set<String> invisibleLayers = const {},
}) sync* {
  for (final layer in page.layers) {
    if (invisibleLayers.contains(layer.id)) continue;
    final selection = InkSelection(
      layer.content
          .whereType<PenElement>()
          .where((pen) {
            final property = pen.property;
            return property.paint.previewColor.a > 0 ||
                property.fillPaint.previewColor.a > 0;
          })
          .map((pen) => PenRenderer(pen, layer.id)),
    );
    for (final row in selection.lines) {
      for (final line in _splitColumns(row)) {
        yield SearchInkLine._(line, profile);
      }
    }
  }
}

// Unlike an explicit selection, a full page may contain unrelated notes at
// the same height. Locate large gaps horizontally, then restore drawing order.
Iterable<InkLine> _splitColumns(InkLine row) sync* {
  final strokes = row.strokes;
  final bounds = row.strokeBounds;
  final indices = List.generate(strokes.length, (i) => i)
    ..sort((a, b) => bounds[a].left.compareTo(bounds[b].left));
  InkLine column(int start, int end) => InkLine.fromStrokes(
    (indices.sublist(start, end)..sort()).map((i) => strokes[i]),
  );
  var right = bounds[indices.first].right;
  var start = 0;
  for (var i = 1; i < indices.length; i++) {
    final rect = bounds[indices[i]];
    if (rect.left - right > row.recognitionBounds.height * 3) {
      yield column(start, i);
      start = i;
    }
    right = max(right, rect.right);
  }
  yield start == 0 ? row : column(start, indices.length);
}

// Model IDs namespace the cache. Use only inputs that affect recognition,
// never element IDs, absolute position or ink color. Round relative positions
// to absorb floating point noise from moving a selection.
String _fingerprint(InkLine line, String profile) {
  final raster = profile != 'ctc-strokes-v1';
  final first = line.strokes.first;
  final point = first.element.points.first;
  final origin = Offset(point.x, point.y) - first.rect.center;
  // At high zoom a whole word can be shorter than one rounding step.
  final unit = min(1.0, line.recognitionBounds.longestSide);
  double relative(double delta) => unit * (delta / unit * 1e5).round();
  final bytes = BytesBuilder(copy: false);
  for (final (index, stroke) in line.strokes.indexed) {
    final center = stroke.rect.center;
    // The points already use local pen axes. Only their centers have
    // moved when a whole selection is rotated.
    final offset =
        line.strokeBounds[index].center -
        line.strokeBounds.first.center -
        origin;
    final pen = stroke.element;
    final property = pen.property;
    final header = Float64List.fromList([
      pen.points.length.toDouble(),
      stroke.shear,
      if (stroke.shear != 0) ...[relative(offset.dx), relative(offset.dy)],
      if (raster) ...[
        pen.zoom ?? 0,
        property.strokeWidth,
        property.thinning,
        property.streamline,
        property.smoothing,
        pen.simulatePressure ? 1 : 0,
        property.paint.previewColor.a > 0 ? 1 : 0,
        property.fillPaint.previewColor.a > 0 ? 1 : 0,
      ],
    ]);
    bytes.add(header.buffer.asUint8List());
    final values = Float64List(pen.points.length * (raster ? 3 : 2));
    var i = 0;
    for (final p in pen.points) {
      values[i++] = relative(p.x - center.dx + offset.dx);
      values[i++] = relative(p.y - center.dy + offset.dy);
      if (raster) values[i++] = p.pressure;
    }
    bytes.add(values.buffer.asUint8List());
  }
  return sha256.convert(bytes.takeBytes()).toString();
}
