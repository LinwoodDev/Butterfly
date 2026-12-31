import 'dart:convert';
import 'dart:math';
import 'dart:ui';

import 'package:archive/archive.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/asset.dart';
import 'package:butterfly/widgets/search.dart';
import 'package:butterfly/services/batch_export.dart';
import 'package:butterfly/services/font.dart';
import 'package:butterfly/services/pdf_annotations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_text.dart' as text;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_svg/flutter_svg.dart' show SvgStringLoader, vg;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_leap/material_leap.dart' show SRGBColor;
import 'package:pdfrx/pdfrx.dart';
import 'package:pdfrx_plus/pdfrx_plus.dart';

import '../helpers/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    configurePdfrxPlus();
    Pdfrx.cacheDirectoryPath = '.';
    await pdfrxFlutterInitialize();
    await initializePdfrxPlus();
    // Load real fonts so a shared test font cannot hide a substitution.
    for (final (family, asset) in [
      ('Roboto', 'Roboto'),
      ('LocalFace', 'Comfortaa'),
    ]) {
      final loader = FontLoader(family)
        ..addFont(rootBundle.load('fonts/$asset-Variable.ttf'));
      await loader.load();
    }
  });
  const red = ElementPaint.solid(color: SRGBColor(0xffff0000));
  final pen = PenElement(
    points: const [
      PathPoint(10, 20, .4),
      PathPoint(50, 20, .9),
      PathPoint(80, 40, .6),
    ],
    property: const PenProperty(paint: red, strokeWidth: 6),
  );
  Future<PdfDocument> export(
    List<List<PadElement>> pages, {
    NoteData? data,
    List<Background> backgrounds = const [],
    PdfExportMode mode = PdfExportMode.vector,
    ImageExportOptions options = const ImageExportOptions(
      width: 100,
      height: 100,
    ),
    PdfRasterizer? rasterize,
  }) async {
    final note = data ?? NoteData(Archive());
    final assets = AssetService();
    final transform = TransformCubit(1);
    final writer = VectorPdfWriter(note, assets, mode);
    try {
      for (final elements in pages) {
        final page = DocumentPage(
          backgrounds: backgrounds,
          layers: [DocumentLayer(content: elements)],
        );
        final viewport = await CameraViewport.build(
          transform,
          note,
          assets,
          page,
        );
        try {
          await writer.addPage(
            options,
            viewport,
            rasterize ?? (_, _) => throw StateError('Unexpected rasterization'),
          );
        } finally {
          for (final r in [
            ...viewport.backgrounds,
            ...viewport.unbakedElements,
          ]) {
            r.dispose();
          }
        }
      }
      final output = await PdfDocument.openData(
        await writer.encode('export.pdf'),
      );
      addTearDown(output.dispose);
      return output;
    } finally {
      await writer.dispose();
      await transform.close();
      await assets.dispose();
    }
  }

  test(
    'rotation, scale and padding keep ink coordinates in PDF points',
    () async {
      final doc = await export(
        [
          [pen],
        ],
        mode: PdfExportMode.ink,
        options: const ImageExportOptions(
          x: 0,
          y: 50,
          width: 100,
          height: 170,
          scale: 2,
          rotation: pi / 2,
          padding: ExportPadding(left: 4, top: 6),
        ),
      );
      final page = doc.pages.single;
      expect(page.width, 78);
      expect(page.height, 132);
      final stroke =
          (await page.loadAnnotationDetails()).single.inkStrokes.single;
      expect(stroke.first.x, closeTo(48, 0.001));
      expect(stroke.first.y, closeTo(112.5, 0.001));
    },
  );

  test(
    'only visible pixels are exported for crops and inverted pages',
    () async {
      final partial = PdfElement(
        source: 'outside.pdf',
        width: 200,
        height: 200,
      );
      final inverted = partial.copyWith(width: 50, height: 50, invert: true);
      final result = await export(
        [
          [partial, pen, inverted],
        ],
        mode: PdfExportMode.ink,
        options: const ImageExportOptions(width: 50, height: 50),
        rasterize: (group, options) async {
          expect(group.map((r) => r.element), [partial, pen, inverted]);
          expect(options.width, 50);
          final recorder = PictureRecorder();
          Canvas(recorder).drawColor(const Color(0xff0000ff), BlendMode.src);
          final picture = recorder.endRecording();
          try {
            return await picture.toImage(50, 50);
          } finally {
            picture.dispose();
          }
        },
      );
      final page = result.pages.single;
      expect((await page.loadPageObjects()).single.type, 3);
      expect(await page.loadAnnotationDetails(), isEmpty);
    },
  );

  SvgElement svgElement(String content) => SvgElement(
    source: Uri.dataFromString(
      '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="50" '
      'viewBox="0 0 20 10">$content</svg>',
      mimeType: 'image/svg+xml',
      encoding: utf8,
    ).toString(),
    position: const Point(90, 10),
    width: -80,
    height: 60,
  );

  test('mirrored SVGs retain CSS colors, holes and vector paths', () async {
    final svg = svgElement('''
      <style>.area { fill: #ff0000; }</style>
      <path class="area" fill-rule="evenodd"
            d="M0 0H10V10H0Z M2 2H8V8H2Z"/>
      <circle cx="15" cy="3" r="2" fill="#0000ff"/>
    ''');
    final result = await export([
      [svg],
    ]);
    final page = result.pages.single;
    expect((await page.loadPageObjects()).map((o) => o.type), [2, 2]);
    expect(await page.loadImages(), isEmpty);
    final image = (await page.render(fullWidth: 100, fullHeight: 100))!;
    try {
      List<int> bgr(int x, int y) {
        final start = (y * image.width + x) * 4;
        return image.pixels.sublist(start, start + 3);
      }

      expect(bgr(86, 40), [0, 0, 255]);
      expect(bgr(70, 40), [255, 255, 255]);
      expect(bgr(30, 28), [255, 0, 0]);
      expect(bgr(30, 52), [255, 255, 255]);
    } finally {
      image.dispose();
    }
  });

  test('complete SVG background tiles stay vector beneath ink', () async {
    final tile = SvgBackground(
      source: svgElement('<circle cx="10" cy="5" r="3"/>').source,
      width: 20,
      height: 10,
      scaleX: 2.5,
      scaleY: 5,
    );
    final result = await export(
      [
        [pen],
      ],
      backgrounds: [tile],
      options: const ImageExportOptions(
        width: 100,
        height: 100,
        renderBackground: true,
      ),
    );
    final objects = await result.pages.single.loadPageObjects();
    expect(objects.map((o) => o.type), [2, 2, 2, 2, 2]);
    expect(objects.first.bounds.left, closeTo(13.125, .01));
    expect(objects[2].bounds.left, closeTo(50.625, .01));
  });

  test(
    'SVG gradients and anchored labels remain vector after mirroring',
    () async {
      final svg = svgElement('''
      <defs><linearGradient id="g">
        <stop offset="0" stop-color="red"/>
        <stop offset="1" stop-color="blue"/>
      </linearGradient></defs>
      <rect width="20" height="10" fill="url(#g)"/>
      <text x="10" y="6" text-anchor="middle" font-family="Roboto"
            font-size="2">Grüße</text>
    ''');
      final doc = await export([
        [svg],
      ]);
      final page = doc.pages.single;
      expect((await page.loadPageObjects()).map((o) => o.type), [5, 1]);
      expect(await page.loadImages(), isEmpty);
      expect((await page.loadText())!.fullText, contains('Grüße'));
      final image = (await page.render(fullWidth: 100, fullHeight: 100))!;
      try {
        expect(image.pixels[4 * (20 * 100 + 15)], greaterThan(225));
        expect(image.pixels[4 * (20 * 100 + 85) + 2], greaterThan(225));
      } finally {
        image.dispose();
      }
    },
  );

  test('font fallback isolates only the run needing Flutter shaping', () async {
    final svg = svgElement('''
      <circle cx="2" cy="2" r="1"/>
      <text x="1" y="4" font-family="Roboto, LocalFace" font-size="2">PDF</text>
      <text x="1" y="8" font-family="MissingFace, Noto Sans Arabic"
            font-size="2">مرحبا</text>
      <circle cx="15" cy="3" r="2" fill="blue"/>
    ''');
    final doc = await export([
      [svg.copyWith(width: 80, position: const Point(10, 10))],
    ]);
    final page = doc.pages.single;
    expect((await page.loadPageObjects()).map((o) => o.type), [2, 1, 3, 2]);
    expect((await page.loadText())!.fullText, contains('PDF'));
  });

  test(
    'a repeating gradient or overflow rasterizes only that element',
    () async {
      for (final svg in [
        svgElement('''
        <defs><linearGradient id="g" spreadMethod="repeat">
          <stop offset="0" stop-color="red"/>
          <stop offset="1" stop-color="blue"/>
        </linearGradient></defs>
        <rect width="20" height="10" fill="url(#g)"/>
      '''),
        svgElement('<rect width="100" height="10"/>'),
      ]) {
        final result = await export(
          [
            [pen, svg, pen],
          ],
          rasterize: (group, options) async {
            expect(group.single.element, svg);
            final recorder = PictureRecorder();
            Canvas(recorder).drawColor(const Color(0xff0000ff), BlendMode.src);
            final picture = recorder.endRecording();
            try {
              return await picture.toImage(10, 10);
            } finally {
              picture.dispose();
            }
          },
        );
        expect(
          (await result.pages.single.loadPageObjects()).map((o) => o.type),
          [2, 3, 2],
        );
      }
    },
  );

  test(
    'SVG text aligns with Flutter for embedded and fallback fonts',
    () async {
      const source = '''
      <svg width="160" height="80" xmlns="http://www.w3.org/2000/svg">
        <rect width="160" height="80" fill="white"/>
        <text x="80" y="30" text-anchor="middle" font-family="Roboto"
              font-size="20">Butterfly</text>
        <text x="80" y="68" text-anchor="middle" font-family="LocalFace, Roboto"
              font-size="20">Butterfly</text>
      </svg>''';
      final svg = SvgElement(
        source: Uri.dataFromString(
          source,
          mimeType: 'image/svg+xml',
        ).toString(),
        width: 160,
        height: 80,
      );
      final doc = await export([
        [svg],
      ], options: const ImageExportOptions(width: 160, height: 80));
      final page = doc.pages.single;
      expect((await page.loadPageObjects()).map((o) => o.type), [2, 1, 3]);
      final pdf = (await page.render(fullWidth: 160, fullHeight: 80))!;
      addTearDown(pdf.dispose);
      final reference = await vg.loadPicture(
        const SvgStringLoader(source),
        null,
      );
      addTearDown(reference.picture.dispose);
      final bitmap = await reference.picture.toImage(160, 80);
      addTearDown(bitmap.dispose);
      final pixels = (await bitmap.toByteData())!.buffer.asUint8List();
      List<int> bounds(List<int> data, int top) {
        var left = 160, right = 0, first = 80, last = 0;
        for (var y = top; y < top + 40; y++) {
          for (var x = 0; x < 160; x++) {
            if (data[(y * 160 + x) * 4] > 128) continue;
            left = min(left, x);
            right = max(right, x);
            first = min(first, y);
            last = max(last, y);
          }
        }
        expect(right, greaterThan(left));
        return [left, first, right, last];
      }

      for (final top in [0, 40]) {
        final target = bounds(pixels, top);
        expect(bounds(pdf.pixels, top), [
          for (final edge in target) closeTo(edge, 2),
        ]);
      }
    },
  );

  test(
    'pack fonts become paths in SVG and Butterfly labels without a plugin',
    () async {
      await FontService(MockButterflyFileSystem()).loadFont(
        'Test.ttf',
        await rootBundle.load('fonts/Comfortaa-Variable.ttf'),
      );
      final svg = SvgElement(
        source: Uri.dataFromString(
          '<svg width="200" height="50"><text x="15" y="35" '
          'font-family="Custom-Test" font-size="24">Office 80</text></svg>',
          mimeType: 'image/svg+xml',
        ).toString(),
        width: 200,
        height: 50,
      );
      final label = TextElement(
        position: const Point(15, 70),
        area: text.TextArea(
          paragraph: text.TextParagraph(
            textSpans: [
              text.TextSpan(
                text: 'Office 80',
                property: const text.DefinedSpanProperty(
                  fontFamily: 'Custom-Test',
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      );
      final result = await export([
        [svg, label],
      ], options: const ImageExportOptions(width: 350, height: 180));
      final page = result.pages.single;
      expect((await page.loadPageObjects()).map((o) => o.type), [2, 2]);
      expect(await page.loadImages(), isEmpty);
      final bitmap = (await page.render(fullWidth: 350, fullHeight: 180))!;
      addTearDown(bitmap.dispose);
      for (final y in [20, 80]) {
        expect(
          bitmap.pixels.sublist(y * 350 * 4, (y + 15) * 350 * 4),
          contains(0),
        );
      }
    },
  );

  test(
    'canvas gradients on shapes, polygons and ink use PDF shadings',
    () async {
      const linear = ElementPaint.gradient();
      const radial = ElementPaint.gradient(gradient: ElementGradient.radial());
      final result = await export([
        [
          ShapeElement(
            firstPosition: const Point(10, 52),
            secondPosition: const Point(90, 92),
            property: const ShapeProperty(
              strokeWidth: 2,
              shape: RectangleShape(fillPaint: linear),
            ),
          ),
          PolygonElement(
            points: const [
              PolygonPoint(10, 10),
              PolygonPoint(40, 10),
              PolygonPoint(40, 30),
              PolygonPoint(10, 10),
            ],
            property: const PolygonProperty(fillPaint: radial, paint: linear),
          ),
          pen.copyWith(property: const PenProperty(paint: linear)),
        ],
      ]);
      final page = result.pages.single;
      expect(await page.loadImages(), isEmpty);
      final types = (await page.loadPageObjects()).map((o) => o.type);
      expect(types, [5, 2, 5, 5, 5]);
      final image = (await page.render(fullWidth: 100, fullHeight: 100))!;
      addTearDown(image.dispose);
      expect(image.pixels[(70 * 100 + 18) * 4], closeTo(26, 6));
      expect(image.pixels[(70 * 100 + 82) * 4], closeTo(230, 6));
    },
  );

  test(
    'SVG geometry keeps dotted lines and rounded fills as PDF paths',
    () async {
      final result = await export([
        [
          ShapeElement(
            firstPosition: const Point(10, 15),
            secondPosition: const Point(90, 15),
            property: const ShapeProperty(
              shape: LineShape(),
              strokeWidth: 3,
              strokeStyle: .dotted,
              gapMultiplier: 2,
            ),
          ),
          ShapeElement(
            firstPosition: const Point(10, 30),
            secondPosition: const Point(90, 90),
            property: const ShapeProperty(
              strokeWidth: 0,
              shape: RectangleShape(topLeftCornerRadius: 40, fillPaint: red),
            ),
          ),
        ],
      ]);
      final page = result.pages.single;
      expect(await page.loadImages(), isEmpty);
      final image = (await page.render(fullWidth: 100, fullHeight: 100))!;
      addTearDown(image.dispose);
      int green(int x, int y) => image.pixels[(y * 100 + x) * 4 + 1];
      expect(green(11, 15), lessThan(80));
      expect(green(18, 15), 255);
      expect(green(11, 31), 255);
      expect(green(50, 60), 0);
    },
  );

  test('plain labels stay searchable with an embedded font', () async {
    final label = TextElement(
      position: const Point(10, 10),
      area: text.TextArea(
        paragraph: text.TextParagraph(
          textSpans: [text.TextSpan(text: 'Grüße\nButterfly')],
        ),
      ),
    );
    final result = await export([
      [label],
    ], options: const ImageExportOptions(width: 500, height: 200));
    final page = result.pages.single;
    final content = (await page.loadText())!.fullText;
    expect(content, contains('Grüße'));
    expect(content, contains('Butterfly'));
    expect((await page.loadPageObjects()).map((o) => o.type), [1, 1]);
  });

  test(
    'strokes, shapes and blank areas stay vector at physical size',
    () async {
      final result = await export(
        [
          [
            pen,
            ShapeElement(
              firstPosition: const Point(20, 50),
              secondPosition: const Point(60, 80),
              property: const ShapeProperty(
                shape: CircleShape(),
                strokeWidth: 3,
              ),
            ),
          ],
          [],
        ],
        options: const ImageExportOptions(width: 100, height: 100, quality: 4),
      );
      expect(result.pages, hasLength(2));
      expect(result.pages.first.width, 75);
      expect(result.pages.first.height, 75);
      expect((await result.pages.first.loadPageObjects()).map((o) => o.type), [
        2,
        2,
      ]);
      expect(await result.pages.last.loadPageObjects(), isEmpty);
      expect(await result.pages.first.loadAnnotationDetails(), isEmpty);
    },
  );

  test('whole source pages retain searchable text and annotations in selected order', () async {
    final source = await PdfDocument.createNew(sourceName: 'source.pdf');
    addTearDown(source.dispose);
    for (final text in ['first', 'second']) {
      final page = await source.editor.addPage(width: 75, height: 75);
      await page.addObjects([
        PdfDrawText(
          text,
          transform: const PdfAffineTransform.translation(8, 10),
        ),
        PdfAddAnnotation(
          PdfAnnotationSpec(
            type: PdfAnnotationType.text,
            bounds: const PdfRect(45, 60, 55, 50),
            content: text,
          ),
        ),
      ]);
    }
    final (note, path) = NoteData(Archive())
        .importPdf(await source.encodePdf());
    PdfElement pdf(int index) =>
        PdfElement(source: path, page: index, width: 100, height: 100);
    final result = await export([
      [pdf(1), pen],
      [pdf(0)],
    ], data: note);
    expect((await result.pages.first.loadText())!.fullText, contains('second'));
    expect((await result.pages.last.loadText())!.fullText, contains('first'));
    expect(
      (await result.pages.first.loadAnnotationDetails())
          .single
          .metadata
          .content,
      'second',
    );
    expect(
      (await result.pages.first.loadPageObjects()).map((o) => o.type),
      containsAll([1, 2]),
    );
    expect((await result.pages.first.loadImages()), isEmpty);
    // Rotating the view back to the page should still copy the page itself.
    final rotated = pdf(0).copyWith(rotation: 45);
    final view = ImageExportOptions(
      width: 100,
      height: 100,
      x: 50,
      y: 50 - 50 * sqrt2,
      rotation: -pi / 4,
    );
    final aligned = await export(
      [
        [rotated],
      ],
      data: note,
      options: view,
    );
    final copy = aligned.pages.single;
    expect((await copy.loadPageObjects()).single.type, 1);
    expect((await copy.loadText())!.fullText, contains('first'));
    expect(
      (await copy.loadAnnotationDetails()).single.metadata.content,
      'first',
    );

    final placed = await export(
      [
        [rotated, pen],
      ],
      data: note,
      options: view.copyWith(
        padding: const ExportPadding(top: 15, left: 15, right: 15, bottom: 15),
      ),
    );
    expect((await placed.pages.single.loadText())!.fullText, contains('first'));
    expect(
      (await placed.pages.single.loadPageObjects()).map((o) => o.type),
      containsAll([5, 2]),
    );
  });

  test(
    'comment waypoints follow each PDF placement and unsaved edits',
    () async {
      final source = await PdfDocument.createNew(sourceName: 'notes.pdf');
      addTearDown(source.dispose);
      final sheet = await source.editor.addPage(width: 100, height: 100);
      await sheet.addObjects([
        PdfAddAnnotation(
          PdfAnnotationSpec(
            type: PdfAnnotationType.text,
            bounds: const PdfRect(10, 80, 30, 60),
            content: 'Old note',
          ),
        ),
      ]);
      final (data, path) = NoteData(Archive())
          .importPdf(await source.encodePdf());
      final pdf = PdfElement(
        id: 'pdf',
        source: path,
        width: 200,
        height: 200,
        position: const Point(10, 20),
        rotation: 90,
      );
      DocumentPage page(PdfElement element) => DocumentPage(
        layers: [
          DocumentLayer(content: [element]),
        ],
      );
      final (saved, id) = data.setPage(page(pdf), 'A');
      final (note, other) = saved.setPage(page(pdf.copyWith(rotation: 0)), 'B');
      final assets = AssetService();
      addTearDown(assets.dispose);
      final original = await searchDocument(
        note,
        id,
        page(pdf),
        'old NOTE',
        assets,
      );
      final point =
          (original.first as WaypointResult).waypoint as PdfCommentWaypoint;
      expect(point.position.x, closeTo(150, .001));
      expect(point.position.y, closeTo(60, .001));
      final edited = page(
        pdf.withAnnotations({
          point.key: {'text': 'Drei', 'x': 10.0},
          'new:test': {'text': 'Drei', 'x': 60.0, 'y': 70.0},
        }),
      );
      final hits = await searchDocument(note, id, edited, 'drei', assets);
      expect(hits.map((e) => e.getPage()), [id, id]);
      expect(hits.map((e) => e.getPosition()!.y), [
        closeTo(80, .001),
        closeTo(140, .001),
      ]);
      expect(edited.waypoints, isEmpty);
      final deleted = page(
        pdf.withAnnotations({
          point.key: {'deleted': true},
        }),
      );
      expect(
        (await searchDocument(
          note,
          id,
          deleted,
          'old note',
          assets,
        )).single.getPage(),
        other,
      );
      final output = await export(
        [edited.content],
        data: note,
        options: const ImageExportOptions(width: 230, height: 230),
      );
      final comments = await output.pages.single.loadAnnotationDetails();
      expect(comments.map((e) => e.metadata.content), ['Drei', 'Drei']);
    },
  );

  test(
    'text highlights survive export and can be removed after reopening',
    () async {
      final doc = await PdfDocument.createNew(sourceName: 'highlight.pdf');
      addTearDown(doc.dispose);
      final sheet = await doc.editor.addPage(width: 75, height: 75);
      await sheet.addObjects([
        PdfDrawText(
          'Hello',
          transform: const PdfAffineTransform.translation(8, 35),
        ),
      ]);
      final notes = await PdfAnnotations.read(sheet);
      final text = await notes.text;
      final selection = text.getRangeFromAB(0, 4);
      final (data, path) = NoteData(Archive()).importPdf(await doc.encodePdf());
      final pdf = PdfElement(
        source: path,
        width: 100,
        height: 100,
      ).withAnnotations({'new:test': notes.highlight(selection)});
      final result = await export([
        [pdf],
      ], data: data);
      final page = result.pages.single;
      final highlight = (await page.loadAnnotationDetails()).single;
      expect(highlight.type, PdfAnnotationType.highlight);
      expect(highlight.quadPoints.single, hasLength(4));
      expect(
        highlight.quadPoints.single.first.x,
        closeTo(selection.bounds.left, .01),
      );
      expect((await page.loadText())!.fullText, contains('Hello'));
      final reopened = await PdfAnnotations.read(page);
      final key = reopened.marks({}).single.key;
      final recolored = await reopened.materialize({
        key: {'color': 0xff00ff00, 'text': 'Important'},
      });
      addTearDown(recolored.dispose);
      final saved = await PdfDocument.openData(await recolored.encodePdf());
      addTearDown(saved.dispose);
      final changed = saved.pages.single;
      final mark = (await changed.loadAnnotationDetails()).single;
      expect(mark.metadata.content, 'Important');
      expect(mark.quadPoints.single, hasLength(4));
      final image = (await changed.render())!;
      addTearDown(image.dispose);
      final pixels = image.pixels;
      expect([
        for (var i = 0; i < pixels.length; i += 4)
          if (pixels[i + 1] > 200 && pixels[i] < 60 && pixels[i + 2] < 60) i,
      ], isNotEmpty);
      final clean = await reopened.materialize({
        key: {'deleted': true},
      });
      addTearDown(clean.dispose);
      expect(await clean.pages.single.loadAnnotationDetails(), isEmpty);
    },
  );

  test(
    'PDF ink preserves color, width and path across a save and reload',
    () async {
      final original = await export([[]]);
      final notes = await PdfAnnotations.read(original.pages.single);
      final (data, path) = NoteData(Archive())
          .importPdf(await original.encodePdf());
      final element = PdfElement(source: path, width: 100, height: 100)
          .withAnnotations({
            'new:pen': notes.ink(
              const [Offset(10, 45), Offset(45, 45), Offset(65, 45)],
              color: const SRGBColor(0xff2244cc),
              width: 6,
            ),
          });
      final restored = PadElement.fromJson(jsonDecode(jsonEncode(element)));
      final doc = await export([
        [restored],
      ], data: data);
      final page = doc.pages.single;
      final ink = (await page.loadAnnotationDetails()).single;
      expect(ink.inkWidth, 6);
      expect(ink.inkStrokes.single, hasLength(3));
      final raster = (await page.render())!;
      addTearDown(raster.dispose);
      final center = (45 * 75 + 30) * 4;
      expect(
        raster.pixels.sublist(center, center + 3),
        unorderedEquals([34, 68, 204]),
      );
      expect(raster.pixels[(43 * 75 + 30) * 4], lessThan(255));
      expect(raster.pixels[(40 * 75 + 30) * 4], 255);
    },
  );

  test(
    'a recolored PDF comment renders in its chosen color after saving',
    () async {
      final original = await export([[]]);
      final notes = await PdfAnnotations.read(original.pages.single);
      final first = await notes.materialize({
        'new:note': notes.comment(const Offset(35, 40), 'Text'),
      });
      addTearDown(first.dispose);
      final reopened = await PdfAnnotations.read(first.pages.single);
      final recolored = await reopened.materialize({
        reopened.marks({}).single.key: {'color': 0xff00ff00},
      });
      addTearDown(recolored.dispose);
      final saved = await PdfDocument.openData(await recolored.encodePdf());
      addTearDown(saved.dispose);
      final page = saved.pages.single;
      final image = (await page.render())!;
      addTearDown(image.dispose);
      final pixels = image.pixels;
      expect(
        [
          for (var i = 0; i < pixels.length; i += 4)
            if (pixels[i + 1] > 200 && pixels[i] < 60 && pixels[i + 2] < 60) i,
        ].length,
        greaterThan(20),
      );
      final comment = (await page.loadAnnotationDetails()).single;
      expect(comment.metadata.content, 'Text');
      expect(comment.color.values, [0, 255, 0, 255]);
    },
  );

  test('editing pop-up comments preserves replies and locked text', () async {
    final bytes = StringBuffer('%PDF-1.7\n');
    final offsets = <int>[];
    for (final body in [
      '/Type /Catalog /Pages 2 0 R',
      '/Type /Pages /Kids [3 0 R] /Count 1',
      '/Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << >> /Annots [4 0 R 5 0 R 6 0 R 7 0 R]',
      '/Type /Annot /Subtype /Text /Rect [20 20 40 40] /NM (note) /Contents (Old) /Popup 5 0 R',
      '/Type /Annot /Subtype /Popup /Rect [60 20 160 60] /NM (popup) /Parent 4 0 R',
      '/Type /Annot /Subtype /Text /Rect [50 50 70 70] /NM (reply) /IRT 4 0 R /Contents (Reply)',
      '/Type /Annot /Subtype /Text /Rect [80 80 100 100] /NM (lock) /F 128 /Contents (Locked)',
    ]) {
      offsets.add(bytes.length);
      bytes.writeln('${offsets.length} 0 obj << $body >> endobj');
    }
    final xref = bytes.length;
    bytes.writeln('xref\n0 8\n0000000000 65535 f ');
    for (final offset in offsets) {
      bytes.writeln('${offset.toString().padLeft(10, '0')} 00000 n ');
    }
    bytes.writeln('trailer << /Size 8 /Root 1 0 R >>\nstartxref\n$xref\n%%EOF');
    final doc = await PdfDocument.openData(utf8.encode(bytes.toString()));
    addTearDown(doc.dispose);
    final notes = await PdfAnnotations.read(doc.pages.single);
    final marks = {for (final m in notes.marks({})) m.key: m};
    expect(marks['id:note']!.canEditText, isTrue);
    expect(marks['id:note']!.editable, isFalse);
    expect(marks['id:lock']!.canEditText, isFalse);
    final changed = await notes.materialize({
      'id:note': {'text': 'Geändert'},
      'id:reply': {'text': 'Antwort'},
      'id:lock': {'text': 'Ignored'},
    });
    addTearDown(changed.dispose);
    final reopened = await PdfDocument.openData(await changed.encodePdf());
    addTearDown(reopened.dispose);
    final saved = {
      for (final m in await reopened.pages.single.loadAnnotationDetails())
        m.id: m,
    };
    expect(saved['note']!.metadata.content, 'Geändert');
    expect(saved['note']!.popupId, 'popup');
    expect(saved['reply']!.replyTo, 'note');
    expect(saved['reply']!.metadata.content, 'Antwort');
    expect(saved['lock']!.metadata.content, 'Locked');
  });

  test('PDF ink only intercepts taps near the actual path', () async {
    final original = await export([[]]);
    final notes = await PdfAnnotations.read(original.pages.single);
    final mark = notes.marks({
      'new:thin': notes.ink(const [Offset(5, 5), Offset(65, 65)], width: 0.5),
    }).single;
    expect(notes.hitTest(mark, const Offset(30, 31)), isTrue);
    expect(notes.hitTest(mark, const Offset(30, 60)), isFalse);
  });

  test('PDF ink can include a single dot', () async {
    final original = await export([
      [pen],
    ]);
    final notes = await PdfAnnotations.read(original.pages.single);
    final copy = await notes.materialize({
      'new:dot': notes.ink(const [Offset(23, 60)]),
    });
    addTearDown(copy.dispose);
    final dot = (await copy.pages.single.loadAnnotationDetails()).single;
    expect(dot.hasAppearance, isTrue);
    final raster = (await copy.pages.single.render())!;
    addTearDown(raster.dispose);
    expect(
      raster.pixels.sublist(58 * 75 * 4, 62 * 75 * 4),
      contains(lessThan(255)),
    );
  });

  test('editing one placement preserves source ink on the other', () async {
    final original = await export([
      [pen],
    ], mode: PdfExportMode.ink);
    final (note, path) = NoteData(Archive())
        .importPdf(await original.encodePdf());
    final source = PdfElement(source: path, width: 100, height: 100);
    final annotations = await PdfAnnotations.read(original.pages.single);
    final key = annotations.marks({}).single.key;
    final edited = source.withAnnotations({
      key: {'deleted': true},
      'new:comment': annotations.comment(const Offset(18, 19), 'Grüße'),
      'new:stroke': annotations.ink(const [
        Offset(20, 54),
        Offset(35, 48),
        Offset(42, 56),
      ]),
    });
    final restored =
        PadElement.fromJson(jsonDecode(jsonEncode(edited))) as PdfElement;
    final result = await export([
      [restored],
      [source],
    ], data: note);
    final changed = await result.pages.first.loadAnnotationDetails();
    expect(changed, hasLength(2));
    expect(
      changed
          .singleWhere((a) => a.type == PdfAnnotationType.text)
          .metadata
          .content,
      'Grüße',
    );
    expect(
      changed
          .singleWhere((a) => a.type == PdfAnnotationType.ink)
          .inkStrokes
          .single
          .first
          .y,
      21,
    );
    final image = (await result.pages.first.render())!;
    addTearDown(image.dispose);
    expect(
      image.pixels.sublist(10 * 75 * 4, 28 * 75 * 4),
      contains(lessThan(255)),
      reason: 'Comment icon',
    );
    expect(image.pixels.sublist(45 * 75 * 4, 60 * 75 * 4), contains(0));
    final untouched = (await result.pages.last.loadAnnotationDetails()).single;
    expect(untouched.inkStrokes.single.first.x, 7.5);
    expect(untouched.hasAppearance, isTrue);
    final placed = await export(
      [
        [restored],
      ],
      data: note,
      options: const ImageExportOptions(width: 200, height: 200),
    );
    expect(await placed.pages.single.loadAnnotationDetails(), hasLength(2));
  });

  test(
    'moving Ink preserves its appearance and updates the centerline',
    () async {
      final original = await export([
        [pen],
      ], mode: PdfExportMode.ink);
      final annotations = await PdfAnnotations.read(original.pages.single);
      final key = annotations.marks({}).single.key;
      final moved = await annotations.materialize({
        key: {'y': -25.0},
      });
      addTearDown(moved.dispose);
      final copy = await PdfDocument.openData(await moved.encodePdf());
      addTearDown(copy.dispose);
      final stroke = (await copy.pages.single.loadAnnotationDetails()).single;
      expect(stroke.inkStrokes.single.first.y, 35);
      expect(stroke.hasAppearance, isTrue);
      final image = (await copy.pages.single.render())!;
      addTearDown(image.dispose);
      expect(image.pixels.sublist(0, 30 * 75 * 4), isNot(contains(0)));
      expect(image.pixels.sublist(30 * 75 * 4), contains(0));
    },
  );

  test(
    'editable ink includes the pressure outline and deletes cleanly',
    () async {
      final doc = await export([
        [pen],
      ], mode: PdfExportMode.ink);
      final note = (await doc.pages.single.loadAnnotationDetails()).single;
      expect(note.type, PdfAnnotationType.ink);
      expect(note.hasAppearance, isTrue);
      expect(note.inkStrokes.single.first.x, 7.5);
      expect(note.inkStrokes.single.first.y, 60);
      Future<bool> hasInk() async {
        final image = (await doc.pages.single.render())!;
        try {
          return image.pixels.contains(0);
        } finally {
          image.dispose();
        }
      }

      expect(await hasInk(), isTrue);
      await doc.editor.removeAnnotation(0, note.index);
      expect(await hasInk(), isFalse);
    },
  );

  test(
    'unsupported paint falls back in place between two vector paths',
    () async {
      final blurred = pen.copyWith(
        property: const PenProperty(paint: ElementPaint.solid(blur: 3)),
      );
      final doc = await export(
        [
          [pen, blurred, pen],
        ],
        rasterize: (group, options) async {
          expect(group.single.element, blurred);
          expect(options.renderBackground, isFalse);
          expect(options.height, lessThan(100));
          final recorder = PictureRecorder();
          Canvas(recorder).drawColor(const Color(0x400000ff), BlendMode.src);
          final picture = recorder.endRecording();
          try {
            return await picture.toImage(10, 10);
          } finally {
            picture.dispose();
          }
        },
      );
      expect((await doc.pages.single.loadPageObjects()).map((o) => o.type), [
        2,
        3,
        2,
      ]);
    },
  );
}
