import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:butterfly/cubits/editor_runtime.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/services/asset.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_text.dart' as text;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_leap/material_leap.dart';
import 'package:xml/xml.dart';

import '../helpers/mocks.dart';

const _stops = [
  ElementGradientStop(color: SRGBColor(0xffff0000)),
  ElementGradientStop(offset: 0.35, color: SRGBColor(0x8000ff00)),
  ElementGradientStop(offset: 1, color: SRGBColor(0x000000ff)),
];
const _linear = ElementPaint.gradient(
  gradient: ElementGradient.linear(
    start: Point(0, 0.5),
    end: Point(1, 0.5),
    stops: _stops,
  ),
);
const _radial = ElementPaint.gradient(
  gradient: ElementGradient.radial(
    focal: Point(0.25, 0.75),
    focalRadius: 0.1,
    stops: _stops,
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<XmlElement> export(
    PadElement element, {
    List<PadElement> others = const [],
    List<Background> backgrounds = const [],
    NoteData? data,
  }) async {
    final document = data ?? NoteData(Archive());
    final page = DocumentPage(
      backgrounds: backgrounds,
      layers: [
        DocumentLayer(id: 'layer', content: [element, ...others]),
      ],
    );
    final assets = AssetService();
    final transform = TransformCubit(1);
    final viewport = await CameraViewport.build(
      transform,
      document,
      assets,
      page,
    );
    final renderer = RendererCubit(MockSettingsCubit());
    addTearDown(() async {
      for (final item in viewport.backgrounds) {
        item.dispose();
      }
      for (final item in viewport.unbakedElements) {
        item.dispose();
      }
      await renderer.close();
      await transform.close();
      await assets.dispose();
    });
    final svg = await renderer.renderSVG(
      document,
      page,
      const SvgExportOptions(width: 100, height: 100),
      assetService: assets,
      cameraViewport: viewport,
    );
    return svg.rootElement;
  }

  test(
    'SVG preserves the size and fill of white labels around a triangle',
    () async {
      final svg = await export(
        ShapeElement(
          firstPosition: const Point(15, 15),
          secondPosition: const Point(80, 60),
          property: const ShapeProperty(
            shape: TriangleShape(),
            paint: ElementPaint.solid(color: SRGBColor.white),
          ),
        ),
        others: [
          for (final (label, position) in const [
            ('a', Point(5.0, 60.0)),
            ('b', Point(75.0, 60.0)),
            ('c', Point(40.0, 5.0)),
          ])
            TextElement(
              position: position,
              scale: 2,
              area: text.TextArea(
                paragraph: text.TextParagraph(
                  textSpans: [
                    text.TextSpan(
                      text: label,
                      property: const text.DefinedSpanProperty(
                        color: SRGBColor.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );

      expect(
        svg.findAllElements('path').single.getAttribute('stroke'),
        '#ffffff',
      );
      final spans = svg.findAllElements('tspan');
      expect(spans.map((span) => span.innerText), ['a', 'b', 'c']);
      for (final span in spans) {
        expect(
          [span.getAttribute('fill'), span.getAttribute('style')],
          [
            '#ffffff',
            allOf(
              contains('font-size: 24.0px;'),
              contains("font-family: 'Roboto', sans-serif;"),
            ),
          ],
        );
      }
    },
  );

  test(
    'SVG lays out rich label text and preserves spaces and XML characters',
    () async {
      final svg = await export(
        TextElement(
          position: const Point(10, 10),
          constraint: const ElementConstraint(size: 80),
          foreground: const SRGBColor(0x80010203),
          scale: -2,
          area: const text.TextArea(
            paragraph: text.TextParagraph(
              property: text.DefinedParagraphProperty(
                alignment: text.HorizontalAlignment.right,
                span: text.DefinedSpanProperty(size: 10),
              ),
              textSpans: [
                text.TextSpan(text: '<&\n\n'),
                text.TextSpan(
                  text: 'a  b',
                  property: text.DefinedSpanProperty(
                    size: 8,
                    color: SRGBColor.white,
                    fontWeight: text.kFontWeightBold,
                    italic: true,
                    underline: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final parsed = XmlDocument.parse(svg.toXmlString());
      final [first, last] = parsed.findAllElements('tspan').toList();
      expect(first.innerText, '<&');
      expect(first.getAttribute('fill'), '#010203');
      expect(double.parse(first.getAttribute('fill-opacity')!), 128 / 255);
      expect(first.getAttribute('style'), contains('font-size: 20.0px;'));
      expect(last.innerText, 'a  b');
      expect(last.getAttribute('fill'), '#ffffff');
      expect(last.getAttribute('style'), contains('font-size: 16.0px;'));
      expect(last.getAttribute('style'), contains('font-weight: 700;'));
      expect(last.getAttribute('style'), contains('font-style: italic;'));
      expect(
        last.getAttribute('style'),
        contains('text-decoration-line: underline;'),
      );
      final firstLine = first.parentElement!;
      final lastLine = last.parentElement!;
      expect(firstLine.getAttribute('xml:space'), 'preserve');
      expect(double.parse(firstLine.getAttribute('x')!), greaterThan(10));
      final firstBaseline = double.parse(firstLine.getAttribute('y')!);
      final lastBaseline = double.parse(lastLine.getAttribute('y')!);
      expect(firstBaseline, greaterThan(10));
      expect(lastBaseline - firstBaseline, greaterThan(20));
    },
  );

  test('SVG keeps the editor line breaks for a constrained label', () async {
    final svg = await export(
      TextElement(
        position: const Point(10, 10),
        constraint: const ElementConstraint(size: 16),
        area: const text.TextArea(
          paragraph: text.TextParagraph(
            textSpans: [text.TextSpan(text: 'abc')],
          ),
        ),
      ),
    );

    expect(svg.findAllElements('text').map((line) => line.innerText), [
      'a',
      'b',
      'c',
    ]);
  });

  XmlElement expectGradient(
    XmlElement svg,
    XmlElement element,
    String attribute,
    String gradientType,
  ) {
    final defs = svg.getElement('defs');
    expect(
      defs,
      isNotNull,
      reason: 'Expected a gradient for ${element.name} $attribute',
    );
    final gradient = defs!
        .findElements(gradientType)
        .singleWhere(
          (gradient) =>
              element.getAttribute(attribute) ==
              'url(#${gradient.getAttribute('id')})',
        );
    expect(gradient.getAttribute('gradientUnits'), 'userSpaceOnUse');
    final stops = gradient.findElements('stop');
    expect(stops.map((s) => double.parse(s.getAttribute('offset')!)), [
      0,
      0.35,
      1,
    ]);
    expect(stops.map((s) => s.getAttribute('stop-color')), [
      '#ff0000',
      '#00ff00',
      '#0000ff',
    ]);
    expect(stops.map((s) => double.parse(s.getAttribute('stop-opacity')!)), [
      1,
      128 / 255,
      0,
    ]);
    return gradient;
  }

  for (final (shape, tag) in const [
    (RectangleShape(fillPaint: _linear), 'path'),
    (CircleShape(fillPaint: _linear), 'ellipse'),
    (TriangleShape(fillPaint: _linear), 'path'),
  ]) {
    test(
      'SVG preserves fill and stroke gradients for ${shape.runtimeType}',
      () async {
        final svg = await export(
          ShapeElement(
            firstPosition: const Point(10, 20),
            secondPosition: const Point(50, 50),
            rotation: 30,
            property: ShapeProperty(
              shape: shape,
              paint: _radial,
              strokeWidth: 4,
            ),
          ),
        );
        final geometry = svg.findAllElements(tag).single;
        expect(
          geometry.parentElement?.getAttribute('transform'),
          contains('rotate(30.0)'),
        );
        final fill = expectGradient(svg, geometry, 'fill', 'linearGradient');
        expect(fill.getAttribute('x1'), '10.0');
        expect(fill.getAttribute('x2'), '50.0');
        expect(fill.getAttribute('y1'), '35.0');
        final stroke = expectGradient(
          svg,
          geometry,
          'stroke',
          'radialGradient',
        );
        double attribute(String name) =>
            double.parse(stroke.getAttribute(name)!);
        final width = 40 * cos(pi / 6) + 30 * sin(pi / 6);
        final height = 40 * sin(pi / 6) + 30 * cos(pi / 6);
        final radius = sqrt(width * width + height * height) / 4;
        expect(attribute('cx'), closeTo(30, 1e-9));
        expect(attribute('cy'), closeTo(35, 1e-9));
        expect(attribute('r'), closeTo(radius, 1e-9));
        expect(attribute('fx'), closeTo(30 - width / 4, 1e-9));
        expect(attribute('fy'), closeTo(35 + height / 4, 1e-9));
        expect(attribute('fr'), closeTo(radius / 5, 1e-9));
      },
    );
  }

  test('SVG preserves the stroke gradient on a horizontal line', () async {
    final svg = await export(
      ShapeElement(
        firstPosition: Point(10, 20),
        secondPosition: Point(50, 20),
        property: const ShapeProperty(
          shape: LineShape(),
          paint: _linear,
          strokeWidth: 4,
        ),
      ),
    );
    final line = svg.findAllElements('line').single;
    final stroke = expectGradient(svg, line, 'stroke', 'linearGradient');
    expect(stroke.getAttribute('x1'), '8.0');
    expect(stroke.getAttribute('x2'), '52.0');
    expect(stroke.getAttribute('y1'), '20.0');
  });

  test('SVG preserves polygon fill and stroke gradients', () async {
    final svg = await export(
      PolygonElement(
        points: const [
          PolygonPoint(10, 10),
          PolygonPoint(50, 10),
          PolygonPoint(50, 50),
          PolygonPoint(10, 10),
        ],
        property: const PolygonProperty(fillPaint: _linear, paint: _radial),
      ),
    );
    final path = svg.findAllElements('path').single;
    expectGradient(svg, path, 'fill', 'linearGradient');
    expectGradient(svg, path, 'stroke', 'radialGradient');
  });

  test('SVG preserves pen fill and outline gradients', () async {
    final svg = await export(
      PenElement(
        points: const [PathPoint(10, 10), PathPoint(50, 10), PathPoint(50, 50)],
        property: const PenProperty(fillPaint: _linear, paint: _radial),
      ),
    );
    final [fill, outline] = svg.findAllElements('path').toList();
    expectGradient(svg, fill, 'fill', 'linearGradient');
    expectGradient(svg, outline, 'fill', 'radialGradient');
    expect(outline.getAttribute('d'), contains(' Q '));
  });

  test('SVG embeds repeating image and SVG paint on a pen', () async {
    final png = img.encodePng(img.Image(width: 8, height: 6));
    final vector = Uint8List.fromList(
      utf8.encode('''
<svg xmlns="http://www.w3.org/2000/svg" width="12" height="10">
  <rect width="12" height="10" fill="red"/>
</svg>'''),
    );
    final (rasterNote, rasterPath) = NoteData(Archive())
        .importTexture(png, 'png');
    final (note, svgPath) = rasterNote.importTexture(vector, 'svg');
    final strokePaint = ElementPaint.image(
      source: rasterPath,
      scale: 2,
      tint: const SRGBColor(0x80ff8000),
    );
    final svg = await export(
      PenElement(
        points: const [PathPoint(10, 10), PathPoint(50, 10), PathPoint(50, 50)],
        property: PenProperty(
          fillPaint: ElementPaint.svg(source: svgPath, scale: 0.5),
          paint: strokePaint,
        ),
      ),
      data: note,
      others: [
        PenElement(
          points: const [PathPoint(20, 70), PathPoint(30, 70)],
          property: PenProperty(paint: strokePaint.withAlpha(255)),
        ),
      ],
    );

    final [fill, outline, secondOutline] = svg.findAllElements('path').toList();
    final [vectorPattern, rasterPattern] = svg
        .findAllElements('pattern')
        .toList();
    for (final (path, pattern, width, height, mime) in [
      (fill, vectorPattern, 6, 5, 'image/svg+xml'),
      (outline, rasterPattern, 16, 12, 'image/png'),
    ]) {
      expect(path.getAttribute('fill'), 'url(#${pattern.getAttribute('id')})');
      expect(pattern.getAttribute('patternUnits'), 'userSpaceOnUse');
      expect(double.parse(pattern.getAttribute('width')!), width);
      expect(double.parse(pattern.getAttribute('height')!), height);
      final href = pattern.getElement('image')!.getAttribute('xlink:href')!;
      expect(Uri.parse(href).data!.mimeType, mime);
    }
    final filter = svg.findAllElements('filter').single;
    expect(
      rasterPattern.getElement('image')!.getAttribute('filter'),
      'url(#${filter.getAttribute('id')})',
    );
    expect(double.parse(outline.getAttribute('fill-opacity')!), 128 / 255);
    expect(secondOutline.getAttribute('fill'), outline.getAttribute('fill'));
    expect(double.parse(secondOutline.getAttribute('fill-opacity')!), 1);
  });

  test('SVG uses the canvas inset for a shape with a wide stroke', () async {
    final svg = await export(
      ShapeElement(
        firstPosition: const Point(10, 20),
        secondPosition: const Point(50, 50),
        property: const ShapeProperty(shape: CircleShape(), strokeWidth: 10),
      ),
    );
    final ellipse = svg.findAllElements('ellipse').single;
    expect(ellipse.getAttribute('rx'), '15.0');
    expect(ellipse.getAttribute('ry'), '10.0');
  });

  test('SVG preserves JPEGs and independent background scales', () async {
    final jpeg = img.encodeJpg(img.Image(width: 8, height: 6));
    final (note, path) = NoteData(Archive()).importImage(jpeg, 'jpg');
    final svg = await export(
      ImageElement(width: 8, height: 12, source: path),
      data: note,
      backgrounds: [
        Background.image(source: path, width: 8, height: 6, scaleX: 2),
      ],
    );
    final images = svg.findAllElements('image');
    expect(images, hasLength(2));
    for (final image in images) {
      final data = Uri.parse(image.getAttribute('xlink:href')!).data!;
      expect(data.mimeType, 'image/jpeg');
      expect(data.contentAsBytes(), jpeg);
      expect(image.getAttribute('preserveAspectRatio'), 'none');
    }
    final tile = svg.findAllElements('pattern').single.getElement('image')!;
    expect(double.parse(tile.getAttribute('width')!), 16);
    expect(double.parse(tile.getAttribute('height')!), 6);
  });

  test('SVG export preserves gradients in embedded SVG images', () async {
    const source = '''
<svg xmlns="http://www.w3.org/2000/svg" width="40" height="30">
  <defs>
    <linearGradient id="gradient">
      <stop offset="0" stop-color="red"/>
      <stop offset="1" stop-color="blue"/>
    </linearGradient>
  </defs>
  <rect width="40" height="30" fill="url(#gradient)"/>
</svg>''';
    final svg = await export(
      SvgElement(
        width: 40,
        height: 30,
        source: Uri.dataFromString(
          source,
          mimeType: 'image/svg+xml',
        ).toString(),
      ),
    );
    final image = svg.findAllElements('image').single;
    final data = Uri.parse(image.getAttribute('xlink:href')!).data!;
    expect(data.contentAsString(), source);
  });
}
