import 'dart:math' as math;
import 'dart:ui';

import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_leap/material_leap.dart' show SRGBColor;
import 'package:pdfrx_plus/pdfrx_plus.dart';
import 'package:perfect_freehand/perfect_freehand.dart' as freehand;

const _key = 'pdfAnnotations';

extension PdfPageChanges on PdfElement {
  Map<String, dynamic> get annotationChanges =>
      (extra[_key] as Map?)?.cast<String, dynamic>() ?? const {};

  PdfElement withAnnotations(Map<String, dynamic> changes) => copyWith(
    extra: changes.isEmpty
        ? ({...extra}..remove(_key))
        : {...extra, _key: changes},
  );
}

typedef PdfMark = ({String key, PdfAnnotationSpec spec, bool editable});

extension PdfCommentEditing on PdfMark {
  SRGBColor get color => SRGBColor.from(
    r: spec.color.red,
    g: spec.color.green,
    b: spec.color.blue,
  );

  bool get canEditText =>
      (spec.type == PdfAnnotationType.text ||
          spec.type == PdfAnnotationType.highlight) &&
      spec.flags & (64 | 128 | 512) == 0;
}

/// Edits belong to the placement. The source PDF and its page cache are shared.
class PdfAnnotations {
  PdfAnnotations._(this.page, this.geometry, this._original, this._parents);
  final Set<String> _parents;

  final PdfPage page;
  final PdfPageGeometry geometry;
  final Map<String, PdfAnnotationDetails> _original;

  static Future<PdfAnnotations> read(
    PdfPage page, {
    bool commentsOnly = false,
  }) async {
    final notes = await page.loadAnnotationDetails();
    final ids = <String>{}, duplicates = <String>{};
    for (final n in notes) {
      if (n.id != null && !ids.add(n.id!)) duplicates.add(n.id!);
    }
    final original = <String, PdfAnnotationDetails>{};
    for (final n in notes) {
      if (n.type != PdfAnnotationType.text &&
          n.type != PdfAnnotationType.highlight &&
          (commentsOnly || n.type != PdfAnnotationType.ink)) {
        continue;
      }
      if (n.flags & (1 | 2 | 32) != 0) continue;
      final id = n.id;
      // Use the occurrence within identical bounds only for missing/duplicate NM.
      final rect = n.bounds;
      final base = id != null && id.isNotEmpty && !duplicates.contains(id)
          ? 'id:$id'
          : 'rect:${n.type.value}:${rect.left}:${rect.bottom}:${rect.right}:${rect.top}';
      var key = base, i = 0;
      while (original.containsKey(key)) {
        key = '$base:${++i}';
      }
      original[key] = n;
    }
    return PdfAnnotations._(
      page,
      await page.loadGeometry(),
      original,
      notes.map((n) => n.replyTo).nonNulls.toSet(),
    );
  }

  Offset toPage(Offset position) {
    final p = geometry.toTopLeft.inverse().apply(
      PdfPoint(position.dx, position.dy),
    );
    return Offset(p.x, p.y);
  }

  Rect bounds(PdfMark mark) => canvasRect(mark.spec.bounds);

  bool hitTest(PdfMark mark, Offset at) {
    final spec = mark.spec;
    final radius = 3 + (spec.inkWidth ?? 0) / 2;
    if (!bounds(mark).inflate(radius).contains(at)) return false;
    final p = toPage(at);
    if (spec.quadPoints.isNotEmpty) {
      return spec.quadPoints.any((q) {
        final xs = q.map((v) => v.x), ys = q.map((v) => v.y);
        return Rect.fromLTRB(
          xs.reduce(math.min),
          ys.reduce(math.min),
          xs.reduce(math.max),
          ys.reduce(math.max),
        ).inflate(3).contains(p);
      });
    }
    if (spec.inkStrokes.isEmpty) return true;
    // The white space inside a loop must not block objects behind the ink.
    for (final stroke in spec.inkStrokes) {
      Offset? last;
      for (final point in stroke) {
        final end = Offset(point.x, point.y);
        final delta = (last ?? end) - end;
        final v = p - end;
        final t = delta.distanceSquared == 0
            ? 0.0
            : ((v.dx * delta.dx + v.dy * delta.dy) / delta.distanceSquared)
                  .clamp(0.0, 1.0);
        if ((v - delta * t).distance <= radius) return true;
        last = end;
      }
    }
    return false;
  }

  Rect canvasRect(PdfRect rect) {
    final r = geometry.toTopLeft.transformRect(rect);
    return Rect.fromLTRB(r.left, r.bottom, r.right, r.top);
  }

  // pdfrx returns unrotated character boxes relative to the page box.
  late final text = page.loadStructuredText();

  int? characterAt(PdfPageText text, Offset at, {bool nearest = false}) {
    final p = toPage(at);
    final point = PdfPoint(
      p.dx - geometry.box.left,
      p.dy - geometry.box.bottom,
    );
    var distance = nearest ? double.infinity : 9.0;
    int? best;
    final rects = text.charRects;
    for (var i = 0; i < rects.length; i++) {
      if (rects[i].isEmpty) continue;
      final d = rects[i].distanceSquaredTo(point);
      if (d < distance) {
        best = i;
        distance = d;
        if (d == 0) break;
      }
    }
    return best;
  }

  Iterable<PdfRect> textBoxes(PdfPageTextRange range) sync* {
    for (final fragment in range.enumerateFragmentBoundingRects()) {
      if (fragment.bounds.isNotEmpty) {
        yield fragment.bounds.translate(geometry.box.left, geometry.box.bottom);
      }
    }
  }

  Map<String, dynamic> highlight(
    PdfPageTextRange range, {
    SRGBColor color = const SRGBColor(0xffffff00),
  }) => {
    'color': color.withValues(a: 255).value,
    'boxes': [
      for (final b in textBoxes(range)) [b.left, b.top, b.right, b.bottom],
    ],
  };

  Map<String, dynamic> comment(Offset position, String text) {
    final p = toPage(position);
    return {'x': p.dx, 'y': p.dy, 'text': text};
  }

  Map<String, dynamic> ink(
    List<Offset> points, {
    SRGBColor color = SRGBColor.black,
    double width = 2,
  }) => {
    'color': color.withValues(a: 255).value,
    'width': width,
    'ink': [
      for (final p in points.map(toPage)) [p.dx, p.dy],
    ],
  };

  Iterable<PdfMark> marks(
    Map<String, dynamic> edits, {
    bool commentsOnly = false,
    bool appearance = false,
  }) sync* {
    for (final key in {
      ..._original.keys,
      ...edits.keys.where((k) => k.startsWith('new:')),
    }) {
      final original = _original[key];
      final locked = original != null && original.flags & (64 | 128 | 512) != 0;
      final change = locked ? const {} : edits[key] as Map? ?? const {};
      if (commentsOnly &&
          (original?.type == PdfAnnotationType.ink || change['ink'] != null)) {
        continue;
      }
      final editable =
          original == null ||
          (!locked &&
              !_parents.contains(original.id) &&
              original.replyTo == null &&
              original.popupId == null &&
              (original.type != PdfAnnotationType.ink ||
                  original.inkStrokes.isNotEmpty));
      if (editable && change['deleted'] == true) continue;
      final dx = editable ? (change['x'] as num?)?.toDouble() ?? 0 : 0.0;
      final dy = editable ? (change['y'] as num?)?.toDouble() ?? 0 : 0.0;
      final points = change['ink'] as List?;
      final strokes =
          original?.inkStrokes ??
          [
            if (points != null)
              [
                for (final p in points)
                  PdfPoint((p[0] as num).toDouble(), (p[1] as num).toDouble()),
              ],
          ];
      final boxes = [
        for (final box in change['boxes'] as List? ?? const [])
          PdfRect(
            (box[0] as num).toDouble(),
            (box[1] as num).toDouble(),
            (box[2] as num).toDouble(),
            (box[3] as num).toDouble(),
          ),
      ];
      final ink = strokes.isNotEmpty;
      final width = (change['width'] as num?)?.toDouble() ?? 2.0;
      final color = switch (change['color']) {
        final int value => SRGBColor(value),
        _ => null,
      };
      final rect =
          original?.bounds ??
          (boxes.isNotEmpty
              ? boxes.boundingRect()
              : ink
              ? _inkBounds(strokes.first, width / 2)
              : const PdfRect(-9, 9, 9, -9));
      final move = PdfAffineTransform.translation(dx, dy);
      yield (
        key: key,
        editable: editable,
        spec: PdfAnnotationSpec(
          type:
              original?.type ??
              (boxes.isNotEmpty
                  ? PdfAnnotationType.highlight
                  : ink
                  ? PdfAnnotationType.ink
                  : PdfAnnotationType.text),
          quadPoints:
              original?.quadPoints ??
              [
                for (final b in boxes)
                  [b.topLeft, b.topRight, b.bottomLeft, b.bottomRight],
              ],
          bounds: move.transformRect(rect),
          id: original?.id ?? key,
          title: original?.metadata.title ?? '',
          subject: original?.metadata.subject ?? '',
          content:
              change['text'] as String? ?? original?.metadata.content ?? '',
          color: color != null
              ? PdfRgba(color.r, color.g, color.b)
              : original?.color ??
                    (ink ? const PdfRgba.black() : const PdfRgba.yellow()),
          commentIcon: appearance && (original == null || color != null),
          inkWidth: original == null && ink ? width : original?.inkWidth,
          flags: original?.flags ?? 4,
          inkStrokes: [for (final s in strokes) s.map(move.apply).toList()],
          inkOutline: appearance && original == null && ink
              ? _outline(strokes.first, dx, dy, width)
              : null,
        ),
      );
    }
  }

  PdfVectorPath _outline(
    List<PdfPoint> points,
    double dx,
    double dy,
    double width,
  ) {
    final path = freehand.getStroke(
      [for (final p in points) freehand.PointVector(p.x + dx, p.y + dy)],
      options: freehand.StrokeOptions(
        size: width,
        thinning: 0,
        streamline: 0.1,
        isComplete: true,
      ),
    );
    final result = PdfVectorPath()..moveTo(path.first.dx, path.first.dy);
    for (final p in path.skip(1)) {
      result.lineTo(p.dx, p.dy);
    }
    return result..close();
  }

  PdfRect _inkBounds(List<PdfPoint> points, double radius) {
    final xs = points.map((p) => p.x), ys = points.map((p) => p.y);
    return PdfRect(
      xs.reduce(math.min) - radius,
      ys.reduce(math.max) + radius,
      xs.reduce(math.max) + radius,
      ys.reduce(math.min) - radius,
    );
  }

  /// The caller owns the returned single-page copy.
  Future<PdfDocument> materialize(Map<String, dynamic> edits) async {
    final copy = await PdfDocument.createNew(sourceName: 'annotations.pdf');
    try {
      copy.pages = [page];
      await copy.assemble();
      final marksByKey = {
        for (final m in marks(edits, appearance: true)) m.key: m,
      };
      // Resolve indices on the private copy and delete from the end.
      final target = await read(copy.pages.single);
      if (edits.keys.any(
        (key) => !key.startsWith('new:') && !target._original.containsKey(key),
      )) {
        throw StateError('PDF annotation is no longer available');
      }
      for (final entry in target._original.entries.toList().reversed) {
        if (!edits.containsKey(entry.key)) continue;
        final mark = marksByKey[entry.key];
        if (mark == null) {
          await copy.editor.removeAnnotation(0, entry.value.index);
        } else if (mark.editable || mark.canEditText) {
          await copy.editor.updateAnnotation(
            0,
            entry.value.index,
            mark.spec,
            preserveAppearance:
                !mark.canEditText || edits[entry.key]['color'] == null,
          );
        }
      }
      await copy.editor.apply(0, [
        for (final m in marksByKey.values)
          if (!_original.containsKey(m.key)) PdfAddAnnotation(m.spec),
      ]);
      return copy;
    } catch (_) {
      await copy.dispose();
      rethrow;
    }
  }
}

Future<PdfDocument> editedPdfPage(PdfPage page, PdfElement element) async =>
    (await PdfAnnotations.read(page)).materialize(element.annotationChanges);
