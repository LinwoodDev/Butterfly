import 'package:butterfly/services/recognition/search_lines.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:dart_leap/dart_leap.dart';
import 'package:flutter_test/flutter_test.dart';

const _image = 'ctc-line-v1';
const _strokes = 'ctc-strokes-v1';

PenElement _pen(String id, double x, [double y = 0]) =>
    PenElement(id: id, points: [PathPoint(x, y), PathPoint(x + 4, y + 24)]);

DocumentPage _page(List<PenElement> strokes) =>
    DocumentPage(layers: [DocumentLayer(content: strokes)]);

void main() {
  test(
    'splits columns without reordering pen movements or indexing hidden ink',
    () {
      final page = DocumentPage(
        layers: [
          DocumentLayer(id: 'hidden', content: [_pen('hidden', 5)]),
          DocumentLayer(
            content: [
              _pen('right', 200),
              _pen('first', 10),
              _pen('second', 0),
              _pen('transparent', 4).copyWith(
                property: const PenProperty(
                  paint: ElementPaint.solid(color: SRGBColor.transparent),
                ),
              ),
              PenElement(id: 'dot', points: const [PathPoint(10, -5)]),
            ],
          ),
        ],
      );
      final lines = searchInkLines(
        page,
        _strokes,
        invisibleLayers: {'hidden'},
      ).toList();
      expect(lines.map((line) => line.elementIds), [
        ['first', 'second', 'dot'],
        ['right'],
      ]);
      expect(lines.first.bounds.contains(const Offset(10, -5)), isTrue);
      expect(lines.last.bounds.contains(const Offset(200, 0)), isTrue);
    },
  );

  test(
    'moving a complete line preserves its hash and updates the hit location',
    () {
      DocumentPage at(double x, double y) => _page([
        _pen('a', x, y).copyWith(rotation: 12, shear: .25),
        _pen('b', x + 12.3, y).copyWith(rotation: 12),
      ]);
      for (final profile in [_image, _strokes]) {
        final before = searchInkLines(at(.1, .2), profile).single;
        final after = searchInkLines(at(1000.1, 2000.2), profile).single;
        expect(after.hash, before.hash);
        expect(after.bounds.left - before.bounds.left, closeTo(1000, .001));
        expect(after.bounds.top - before.bounds.top, closeTo(2000, .001));
      }
    },
  );

  test(
    'a rotated block keeps its rows, columns, stroke order and cached text',
    () {
      DocumentPage block(bool rotated) {
        PenElement pen(String id, double x, double y) =>
            rotated ? _pen(id, -y, x).copyWith(rotation: 90) : _pen(id, x, y);
        return _page([
          pen('c', 180, 0),
          pen('b', 30, 0),
          pen('a', 0, 0),
          pen('d', 0, 50),
        ]);
      }

      for (final profile in [_image, _strokes]) {
        final original = searchInkLines(block(false), profile);
        final rotated = searchInkLines(block(true), profile).toList();
        expect(rotated.map((l) => l.elementIds), [
          ['b', 'a'],
          ['c'],
          ['d'],
        ]);
        expect(rotated.map((l) => l.hash), original.map((l) => l.hash));
        expect(
          rotated.last.bounds.center.dx,
          lessThan(rotated.first.bounds.center.dx),
        );
      }
    },
  );

  test('distinguishes different strokes drawn at very high zoom', () {
    SearchInkLine stroke(double x) => searchInkLines(
      _page([
        PenElement(
          zoom: 1e9,
          property: const PenProperty(strokeWidth: 2e-9),
          points: [const PathPoint(0, 0), PathPoint(x, 2e-8)],
        ),
      ]),
      _strokes,
    ).single;
    expect(stroke(1e-8).hash, isNot(stroke(-1e-8).hash));
  });

  test(
    'changing stroke width invalidates raster input but not pen movements',
    () {
      final pen = _pen('a', 0);
      final wider = pen.copyWith(
        property: pen.property.copyWith(strokeWidth: 10),
      );
      String hash(PenElement element, String profile) =>
          searchInkLines(_page([element]), profile).single.hash;
      expect(hash(wider, _image), isNot(hash(pen, _image)));
      expect(hash(wider, _strokes), hash(pen, _strokes));
    },
  );

  test('invalidates edited ink while reusing unaffected lines', () {
    final a = _pen('a', 0);
    final b = _pen('b', 10);
    List<String> hashes(PenElement first, PenElement second) => searchInkLines(
      _page([first, second, _pen('other', 0, 100)]),
      _strokes,
    ).map((l) => l.hash).toList();
    final original = hashes(a, b);
    for (final changed in [
      hashes(b, a),
      hashes(a, _pen('b', 12)),
      hashes(a.copyWith(rotation: 15), b),
    ]) {
      expect(changed.first, isNot(original.first));
      expect(changed.last, original.last);
    }
  });
}
