import 'dart:math';

import 'package:archive/archive.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/dialogs/constraints.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/selections/selection.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/widgets/color_field.dart';
import 'package:butterfly/widgets/texture_paint_field.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';

const _red = SRGBColor(0xffff0000);
const _blue = SRGBColor(0xff0000ff);
const _green = SRGBColor(0xff00ff00);

void main() {
  testWidgets(
    'editing drawn textures preserves individual patterns and bounds',
    (tester) async {
      final textures = [
        TextureElement(
          id: 'first',
          texture: PatternTemplate.ruled.create(),
          secondPosition: const Point(100, 100),
        ),
        TextureElement(
          id: 'second',
          texture: PatternTemplate.quadDark.create(),
          secondPosition: const Point(50, 200),
        ),
      ];
      final bloc = await _pumpSelection(tester, textures);
      tester.widget<ColorField>(find.byType(ColorField)).onChanged!(_green);
      await tester.pumpAndSettle();

      expect(
        _elements<TextureElement>(bloc),
        textures.map(
          (e) => e.copyWith(texture: e.texture.copyWith(boxColor: _green)),
        ),
      );
    },
  );

  testWidgets('the shear editor accepts angles from -89 to 89 degrees', (
    tester,
  ) async {
    final bloc = await _pumpSelection(tester, [
      ShapeElement(id: 'first', secondPosition: const Point(100, 100)),
      ShapeElement(id: 'second', secondPosition: const Point(50, 200)),
    ]);
    final shear = find.widgetWithText(ExactSlider, 'Shear');
    final slider = find.descendant(of: shear, matching: find.byType(Slider));
    final input = find.descendant(of: shear, matching: find.byType(TextField));
    final maxShear = tan(89 * pi / 180);

    void expectSelectedShear(double value) => expect(
      _elements<ShapeElement>(bloc).map((element) => element.shear),
      everyElement(closeTo(value, 1e-10)),
    );

    final control = tester.widget<Slider>(slider);
    expect(control.min, -89);
    expect(control.max, 89);
    for (final endpoint in [control.min, control.max]) {
      control.onChangeEnd!(endpoint);
      await tester.pumpAndSettle();
      expectSelectedShear(endpoint.sign * maxShear);
    }

    final validShear = tan(45.25 * pi / 180);
    await tester.enterText(input, '45.25');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expectSelectedShear(validShear);

    for (final angle in ['-450', '270', '-89.999', '89.999']) {
      await tester.enterText(input, angle);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(input).decoration?.errorText, isNotNull);
      expectSelectedShear(validShear);
    }
  });

  testWidgets(
    'recoloring selected pen strokes preserves their other settings',
    (tester) async {
      const first = PenProperty(
        strokeWidth: 3,
        thinning: 0.2,
        fillPaint: ElementPaint.solid(color: _red),
      );
      const second = PenProperty(
        strokeWidth: 12,
        thinning: 0.8,
        paint: ElementPaint.solid(color: SRGBColor(0x80000000), blur: 2),
        fillPaint: ElementPaint.solid(color: _blue),
      );
      final bloc = await _pumpSelection(tester, [
        PenElement(
          id: 'first',
          points: const [
            PathPoint(10, 10),
            PathPoint(50, 50),
            PathPoint(90, 10),
          ],
          property: first,
        ),
        PenElement(
          id: 'second',
          points: const [
            PathPoint(10, 60),
            PathPoint(50, 100),
            PathPoint(90, 60),
          ],
          property: second,
        ),
      ]);

      _changePaintColor(tester, 'Stroke', _green);
      await tester.pumpAndSettle();

      expect(_elements<PenElement>(bloc).map((e) => e.property), [
        first.copyWith(paint: const ElementPaint.solid(color: _green)),
        second.copyWith(
          paint: const ElementPaint.solid(
            color: SRGBColor(0x8000ff00),
            blur: 2,
          ),
        ),
      ]);
    },
  );

  testWidgets('editing selected shapes preserves their individual geometry', (
    tester,
  ) async {
    const first = ShapeProperty(
      shape: RectangleShape(topLeftCornerRadius: 4),
      strokeWidth: 3,
      dashMultiplier: 2,
    );
    const second = ShapeProperty(
      shape: CircleShape(),
      strokeWidth: 12,
      paint: ElementPaint.solid(color: _blue),
      gapMultiplier: 3,
    );
    final bloc = await _pumpSelection(tester, [
      ShapeElement(
        id: 'first',
        secondPosition: const Point(100, 100),
        property: first,
      ),
      ShapeElement(
        id: 'second',
        secondPosition: const Point(100, 100),
        property: second,
      ),
    ]);

    tester
        .widget<DropdownMenu<StrokeStyle>>(
          find.byType(DropdownMenu<StrokeStyle>),
        )
        .onSelected!(StrokeStyle.dotted);
    await tester.pumpAndSettle();

    expect(_elements<ShapeElement>(bloc).map((e) => e.property), [
      first.copyWith(strokeStyle: StrokeStyle.dotted),
      second.copyWith(strokeStyle: StrokeStyle.dotted),
    ]);

    _changePaintColor(tester, 'Fill', _green);
    await tester.pumpAndSettle();

    const fill = ElementPaint.solid(color: SRGBColor(0x0000ff00));
    expect(_elements<ShapeElement>(bloc).map((e) => e.property), [
      first.copyWith(
        strokeStyle: StrokeStyle.dotted,
        shape: const RectangleShape(topLeftCornerRadius: 4, fillPaint: fill),
      ),
      second.copyWith(
        strokeStyle: StrokeStyle.dotted,
        shape: const CircleShape(fillPaint: fill),
      ),
    ]);
  });

  testWidgets('switching between closed shapes preserves each fill', (
    tester,
  ) async {
    const fills = [
      ElementPaint.solid(color: _red, blur: 2),
      ElementPaint.gradient(gradient: ElementGradient.radial(radius: 0.3)),
      ElementPaint.image(source: 'fill.png', scale: 0.5),
      ElementPaint.svg(source: 'fill.svg', tint: _green),
    ];
    var shapes = <PathShape>[
      for (final fill in fills) RectangleShape(fillPaint: fill),
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          LeapLocalizations.delegate,
        ],
        home: Scaffold(
          body: SingleChildScrollView(
            child: ShapeView(
              shape: shapes.first,
              onChanged: (change) => shapes = shapes.map(change).toList(),
            ),
          ),
        ),
      ),
    );

    Future<void> selectShape(String name) async {
      tester
          .widget<DropdownMenu<String>>(find.byType(DropdownMenu<String>))
          .onSelected!(name);
      await tester.pumpAndSettle();
    }

    await selectShape('Triangle');
    expect(shapes, [for (final fill in fills) TriangleShape(fillPaint: fill)]);
    await selectShape('Line');
    await selectShape('Circle');
    expect(shapes, everyElement(const CircleShape()));
  });

  testWidgets('changing table border width preserves color and style', (
    tester,
  ) async {
    const first = TableBorderProperty(color: _red, width: 3);
    const second = TableBorderProperty(
      color: _blue,
      width: 12,
      strokeStyle: StrokeStyle.dotted,
    );
    final bloc = await _pumpSelection(tester, [
      TableElement(id: 'first', border: first),
      TableElement(id: 'second', border: second),
    ]);

    tester
        .widget<ExactSlider>(find.widgetWithText(ExactSlider, 'Stroke width'))
        .onChangeEnd!(8);
    await tester.pumpAndSettle();

    expect(_elements<TableElement>(bloc).map((e) => e.border), [
      first.copyWith(width: 8),
      second.copyWith(width: 8),
    ]);
  });

  testWidgets('editing constraint width preserves each fixed height', (
    tester,
  ) async {
    var constraints = <ElementConstraints?>[
      const FixedElementConstraints(120, 100),
      const FixedElementConstraints(180, 160),
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ConstraintsView(
              initialConstraints: constraints.first,
              onChanged: (change) =>
                  constraints = constraints.map(change).toList(),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Constraints'));
    await tester.pumpAndSettle();
    final width = find.descendant(
      of: find.widgetWithText(TextFormField, 'Width'),
      matching: find.byType(TextField),
    );
    tester.widget<TextField>(width).onSubmitted!('240');
    await tester.pumpAndSettle();

    expect(constraints, [
      const FixedElementConstraints(120, 240),
      const FixedElementConstraints(180, 240),
    ]);
  });
}

Iterable<T> _elements<T extends PadElement>(DocumentBloc bloc) =>
    (bloc.state as DocumentLoadSuccess).page.layers.single.content
        .whereType<T>();

void _changePaintColor(WidgetTester tester, String title, SRGBColor color) {
  final paint = find.widgetWithText(TexturePaintField, title);
  final field = find.descendant(of: paint, matching: find.byType(ColorField));
  tester.widget<ColorField>(field).onChanged!(color);
}

Future<DocumentBloc> _pumpSelection(
  WidgetTester tester,
  List<PadElement> elements,
) async {
  final fileSystem = MockButterflyFileSystem();
  final settings = fileSystem.settingsCubit as MockSettingsCubit;
  when(() => settings.state)
      .thenReturn(const ButterflySettings(autosave: false));
  when(() => settings.stream).thenAnswer((_) => const Stream.empty());
  final controller = EditorController(
    settings,
    TransformCubit(1),
    CameraViewport.unbaked(),
  );
  final window = WindowCubit(fullScreen: false);
  final page = DocumentPage(
    layers: [DocumentLayer(id: 'layer', content: elements)],
  );
  final (data, pageName) = NoteData(Archive()).setPage(page, 'Page');
  final bloc = DocumentBloc(
    fileSystem,
    controller,
    window,
    data,
    const AssetLocation(path: 'multi-selection-test.bfly'),
    null,
    page,
    pageName,
  );
  addTearDown(() async {
    await bloc.close();
    await controller.close();
    await window.close();
  });

  final selection = Selection.fromList(
    elements.map(Renderer.fromInstance).toList(),
  )!;
  await tester.pumpWidget(
    BlocProvider.value(
      value: bloc,
      child: MaterialApp(
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          LeapLocalizations.delegate,
        ],
        home: Scaffold(
          body: Builder(
            builder: (context) => SingleChildScrollView(
              child: Column(children: selection.buildProperties(context)),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return bloc;
}
