import 'dart:math';
import 'dart:ui';

import 'package:archive/archive.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly/helpers/rect.dart';
import 'package:butterfly/renderers/foregrounds/select.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/painting.dart' show Axis;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:material_leap/material_leap.dart';
import 'package:lw_sysapi/lw_sysapi.dart';

class _Context extends Mock implements EventContext {}

class _Controller extends Mock implements EditorController {}

class _Renderers extends Mock implements RendererCubit {}

class _Settings extends Mock implements SettingsCubit {}

class _Bloc extends Mock implements DocumentBloc {}

class _State extends Mock implements DocumentLoadSuccess {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    registerFallbackValue(Rect.zero);
    registerFallbackValue(Offset.zero);
  });

  test('Select All respects visibility, locks and explicit filters', () {
    final controller = _Controller();
    final bloc = _Bloc();
    final state = _State();
    final renderers = _Renderers();
    final view = EditorViewCubit();
    addTearDown(view.close);
    final handler = SelectHandler(SelectTool());
    ShapeRenderer shape(int x, String layer, String collection) =>
        ShapeRenderer(
          ShapeElement(
            collection: collection,
            firstPosition: Point(x.toDouble(), 0),
            secondPosition: Point(x + 10.0, 10),
          ),
          layer,
        );
    final current = shape(0, 'active', 'a');
    final otherLayer = shape(20, 'other', 'a');
    final otherCollection = shape(40, 'active', 'b');
    final hidden = shape(60, 'hidden', 'a');
    when(() => bloc.state).thenReturn(state);
    when(() => state.invisibleLayers).thenReturn({'hidden'});
    when(() => state.currentLayer).thenReturn('active');
    when(() => state.currentCollection).thenReturn('a');
    when(() => bloc.editorController).thenReturn(controller);
    when(() => bloc.refreshForegrounds()).thenAnswer((_) async {});
    when(() => controller.viewCubit).thenReturn(view);
    when(() => controller.rendererCubit).thenReturn(renderers);
    when(() => renderers.renderers)
        .thenReturn([current, otherLayer, otherCollection, hidden]);

    handler.selectAll(bloc);
    expect(
      handler.getSelectionRect(),
      current.rect.expandToInclude(otherCollection.rect),
    );
    view.updateLocks(locks: const PersistentLockState(lockLayer: true));
    handler.selectAll(bloc, (e) => e.element.collection == 'a');
    expect(handler.getSelectionRect(), current.rect);
    view.updateLocks(locks: const PersistentLockState(lockCollection: true));
    handler.selectAll(bloc);
    expect(
      handler.getSelectionRect(),
      current.rect.expandToInclude(otherLayer.rect),
    );
    view.updateLocks(
      locks: const PersistentLockState(lockLayer: true, lockCollection: true),
    );
    handler.selectAll(bloc);
    expect(handler.getSelectionRect(), current.rect);
    handler.selectAll(bloc, (e) => e == otherCollection);
    expect(handler.getSelectionRect(), isNull);
  });

  test('copying clears invisible selection hit targets', () async {
    final context = _Context();
    final controller = _Controller();
    final bloc = _Bloc();
    final state = _State();
    final transform = TransformCubit(1);
    addTearDown(transform.close);
    final handler = SelectHandler(SelectTool());
    final stroke = PenRenderer(
      PenElement(points: const [PathPoint(100, 100), PathPoint(200, 200)]),
      '',
    );
    when(() => bloc.state).thenReturn(state);
    when(() => bloc.isClosed).thenReturn(false);
    when(() => state.data).thenReturn(NoteData(Archive()));
    when(() => bloc.editorController).thenReturn(controller);
    when(() => controller.transformCubit).thenReturn(transform);
    when(() => bloc.refresh()).thenAnswer((_) async {});
    when(() => context.getDocumentBloc()).thenReturn(bloc);
    when(() => context.getCameraTransform()).thenReturn(transform.state);
    when(() => context.getSettings()).thenReturn(const ButterflySettings());
    when(() => context.getViewState()).thenReturn(const EditorViewState());
    when(() => context.isCtrlPressed).thenReturn(false);
    when(() => context.refresh()).thenAnswer((_) async {});
    when(
      () => bloc.rayCast(any(), any(), useCollection: false, useLayer: false),
    ).thenAnswer((_) async => {stroke});
    handler.onTapUp(
      TapUpDetails(localPosition: const Offset(150, 150), kind: .touch),
      context,
    );
    await pumpEventQueue();
    const down = PointerDownEvent(position: Offset(150, 150));
    expect(handler.getSelectionRect(), isNotNull);
    expect(handler.canChange(down, context), isFalse);

    await handler.copySelection(bloc, InternalClipboardManager());

    expect(handler.getSelectionRect(), isNull);
    expect(handler.canChange(down, context), isTrue);
  });

  for (final axis in Axis.values) {
    test('issue #1382: SVG stays visible and selected after $axis flip', () {
      final controller = _Controller();
      final bloc = _Bloc();
      final camera = TransformCubit(1);
      addTearDown(camera.close);
      when(() => bloc.editorController).thenReturn(controller);
      when(() => bloc.refresh()).thenAnswer((_) async {});
      when(() => controller.transformCubit).thenReturn(camera);

      const bounds = Rect.fromLTWH(100, 150, 120, 80);
      final handler = SelectHandler(SelectTool());
      final original = SvgRenderer(
        SvgElement(
          id: 'svg',
          source: 'test.svg',
          position: const Point(100, 150),
          width: bounds.width,
          height: bounds.height,
        ),
      );
      addTearDown(original.dispose);
      handler.transform(bloc, null, next: [original]);

      final flipped = original.flip(axis: axis, selectionRect: bounds)!;
      addTearDown(flipped.dispose);
      expect(
        handler.onRendererUpdated(
          const DocumentPage(),
          original,
          <Renderer<PadElement>>[flipped],
        ),
        isTrue,
      );
      expect(flipped.isVisible(bounds), isTrue);
      expect(handler.getSelectionRect(), bounds);
    });
  }

  group('issue #1340: selection grid snapping', () {
    for (final rotation in [0.0, pi / 2]) {
      for (final corner in [null, SelectionTransformCorner.bottomRight]) {
        test('view $rotation, corner $corner', () {
          final context = _Context();
          final controller = _Controller();
          final settings = _Settings();
          final bloc = _Bloc();
          final handler = SelectHandler(SelectTool());
          final camera = CameraTransform(1, const Offset(35, -22), 2, rotation);
          final transformCubit = TransformCubit(1)..emit(camera);
          addTearDown(transformCubit.close);
          final grid = GridHandler(
            GridTool(
              xSize: 20,
              ySize: 20,
              xOffset: 6,
              yOffset: 8,
              zoomDependent: true,
              positionDependent: true,
            ),
          );
          when(() => bloc.editorController).thenReturn(controller);
          when(() => bloc.refresh()).thenAnswer((_) async {});
          when(() => controller.transformCubit).thenReturn(transformCubit);
          when(() => controller.settingsCubit).thenReturn(settings);
          when(() => settings.state).thenReturn(const ButterflySettings());
          when(() => context.getCameraTransform()).thenReturn(camera);
          when(() => context.getToolState()).thenReturn(
            ToolRuntimeState(handler: handler, toggleableHandlers: {0: grid}),
          );
          when(() => context.viewportSize).thenReturn(const Size(800, 600));
          when(() => context.isShiftPressed).thenReturn(false);
          when(() => context.isAltPressed).thenReturn(false);
          when(() => context.refreshForegrounds()).thenAnswer((_) async {});
          final shape = ShapeRenderer(
            ShapeElement(
              firstPosition: const Point(100, 100),
              secondPosition: const Point(200, 200),
            ),
          );
          final selection = rotation == 0
              ? const Rect.fromLTWH(100, 100, 100, 100)
              : const Rect.fromLTWH(-200, 100, 100, 100);
          final anchor = corner == null
              ? selection.topLeft
              : selection.bottomRight;
          final start = corner == null
              ? selection.center
              : anchor + const Offset(10, 10);
          final delta = const Offset(27, 38);
          Offset toWorld(Offset point) => point.rotate(Offset.zero, -rotation);
          handler.transform(
            bloc,
            corner,
            next: [shape],
            position: toWorld(start),
          );
          handler.onScaleUpdate(
            ScaleUpdateDetails(
              localFocalPoint: camera.globalToLocal(toWorld(start + delta)),
              pointerCount: 1,
            ),
            context,
          );
          final transformed = handler
              .createForegrounds(
                controller,
                NoteData(Archive()),
                DocumentPage(),
                DocumentInfo(),
              )
              .whereType<RectSelectionForegroundRenderer>()
              .single;
          final target = toWorld(anchor + delta);
          final expected = camera.localToGlobal(
            grid.getPointerPosition(
              camera.globalToLocal(target),
              const Size(800, 600),
              camera,
            ),
          );
          final actual = transformed.corners[corner == null ? 0 : 2];
          expect(actual.dx, closeTo(expected.dx, 1e-7));
          expect(actual.dy, closeTo(expected.dy, 1e-7));
        });
      }
    }
  });

  group('issue #1323: selecting straight lines', () {
    for (final (name, end) in [
      ('horizontal', const Point<double>(300, 100)),
      ('vertical', const Point<double>(100, 300)),
      ('diagonal', const Point<double>(300, 300)),
    ]) {
      for (final (rotation, viewRotation) in [
        (0.0, 0.0),
        (90.0, 0.0),
        (0.0, pi / 2),
      ]) {
        test(
          '$name line remains interactive (element $rotation, view $viewRotation)',
          () async {
            final context = _Context();
            final controller = _Controller();
            final settings = _Settings();
            final bloc = _Bloc();
            final handler = SelectHandler(SelectTool());
            final camera = CameraTransform(1, Offset.zero, 1, viewRotation);
            final transformCubit = TransformCubit(1)..emit(camera);
            addTearDown(transformCubit.close);
            when(() => controller.transformCubit).thenReturn(transformCubit);
            when(() => controller.settingsCubit).thenReturn(settings);
            when(() => settings.state).thenReturn(const ButterflySettings());
            final line = ShapeRenderer(
              ShapeElement(
                rotation: rotation,
                firstPosition: const Point(100, 100),
                secondPosition: end,
                property: const ShapeProperty(shape: LineShape()),
              ),
            );
            final midpoint = line.rect.center;
            final localMidpoint = camera.globalToLocal(midpoint);
            when(() => context.getCameraTransform()).thenReturn(camera);
            when(() => context.getSettings())
                .thenReturn(const ButterflySettings());
            when(() => context.getViewState())
                .thenReturn(const EditorViewState());
            when(() => context.getDocumentBloc()).thenReturn(bloc);
            when(() => context.isCtrlPressed).thenReturn(false);
            when(() => context.refresh()).thenAnswer((_) async {});
            when(
              () => bloc.rayCast(
                any(),
                any(),
                useCollection: false,
                useLayer: false,
              ),
            ).thenAnswer((invocation) async {
              final position = invocation.positionalArguments[0] as Offset;
              final radius = invocation.positionalArguments[1] as double;
              return line.getHitCalculator().hitPolygon(
                    Rect.fromCircle(
                      center: position,
                      radius: radius,
                    ).toPolygon(),
                  )
                  ? {line}
                  : {};
            });

            expect(line.expandedRect.isEmpty, isFalse);
            expect(
              line.getHitCalculator().hitPolygon(
                Rect.fromCircle(center: midpoint, radius: 5).toPolygon(),
              ),
              isTrue,
            );
            handler.onTapUp(
              TapUpDetails(
                localPosition: localMidpoint,
                kind: PointerDeviceKind.touch,
              ),
              context,
            );
            await pumpEventQueue();

            expect(handler.getSelectionRect(), isNotNull);
            expect(
              handler.canChange(
                PointerDownEvent(position: localMidpoint),
                context,
              ),
              isFalse,
              reason: 'A selected line must retain its transform hit target.',
            );
            final foreground = handler
                .createForegrounds(
                  controller,
                  NoteData(Archive()),
                  DocumentPage(),
                  DocumentInfo(),
                )
                .whereType<RectSelectionForegroundRenderer>()
                .single;
            expect(foreground.rect.isEmpty, isFalse);
            if (rotation == 0 && viewRotation == 0) {
              expect(
                foreground.rect,
                Rect.fromPoints(
                  const Offset(100, 100),
                  Offset(end.x, end.y),
                ).inflate(line.element.property.strokeWidth / 2),
              );
            }
            expect(line.element.firstPosition, const Point(100, 100));
            expect(line.element.secondPosition, end);
          },
        );
      }
    }
  });

  test(
    'repeated taps step through overlapping elements in reverse paint order',
    () async {
      final context = _Context();
      final bloc = _Bloc();
      final handler = SelectHandler(SelectTool());
      const camera = CameraTransform(1, Offset.zero, 1, 0);
      final stack = {
        for (final size in [300.0, 250.0, 200.0])
          ShapeRenderer(
            ShapeElement(
              firstPosition: const Point(0, 0),
              secondPosition: Point(size, size),
            ),
          ),
      };
      when(() => context.getCameraTransform()).thenReturn(camera);
      when(() => context.getSettings()).thenReturn(const ButterflySettings());
      when(() => context.getViewState()).thenReturn(const EditorViewState());
      when(() => context.getDocumentBloc()).thenReturn(bloc);
      when(() => context.isCtrlPressed).thenReturn(false);
      when(() => context.refresh()).thenAnswer((_) async {});
      when(
        () => bloc.rayCast(any(), any(), useCollection: false, useLayer: false),
      ).thenAnswer((_) async => stack);
      // The hit tolerance can include an object just outside its bounds.
      for (final point in [const Offset(100, 100), const Offset(-1, 100)]) {
        for (final item in [...stack.toList().reversed, stack.last]) {
          handler.onTapUp(
            TapUpDetails(localPosition: point, kind: PointerDeviceKind.mouse),
            context,
          );
          await pumpEventQueue();
          expect(handler.getSelectionRect(), item.expandedRect);
        }
      }
    },
  );

  test(
    'clicking outside a selection removes its transform hit target',
    () async {
      final context = _Context();
      final bloc = _Bloc();
      final handler = SelectHandler(SelectTool());
      const camera = CameraTransform(1, Offset.zero, 1, 0);
      final selected = ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(100, 100),
          secondPosition: const Point(200, 200),
        ),
      );
      when(() => context.getCameraTransform()).thenReturn(camera);
      when(() => context.getSettings()).thenReturn(const ButterflySettings());
      when(() => context.getViewState()).thenReturn(const EditorViewState());
      when(() => context.getDocumentBloc()).thenReturn(bloc);
      when(() => context.isCtrlPressed).thenReturn(false);
      when(() => context.refresh()).thenAnswer((_) async {});
      when(
        () => bloc.rayCast(any(), any(), useCollection: false, useLayer: false),
      ).thenAnswer((invocation) async {
        final position = invocation.positionalArguments.first as Offset;
        return position == const Offset(150, 150) ? {selected} : {};
      });

      handler.onTapUp(
        TapUpDetails(
          localPosition: const Offset(150, 150),
          kind: PointerDeviceKind.mouse,
        ),
        context,
      );
      await pumpEventQueue();
      final inside = PointerDownEvent(position: const Offset(150, 150));
      expect(handler.getSelectionRect(), isNotNull);
      expect(handler.canChange(inside, context), isFalse);

      handler.onTapUp(
        TapUpDetails(
          localPosition: const Offset(400, 400),
          kind: PointerDeviceKind.mouse,
        ),
        context,
      );
      await pumpEventQueue();
      expect(handler.getSelectionRect(), isNull);
      expect(handler.canChange(inside, context), isTrue);
    },
  );

  test(
    'rotated rectangle preview and hit test match both drag directions',
    () async {
      final context = _Context();
      final controller = _Controller();
      final settings = _Settings();
      final bloc = _Bloc();
      final handler = SelectHandler(
        SelectTool(hitElementMode: HitElementMode.full),
      );
      const camera = CameraTransform(1, Offset(35, -22), 2, -pi / 3);
      final transformCubit = TransformCubit(1)..emit(camera);
      addTearDown(transformCubit.close);
      when(() => controller.transformCubit).thenReturn(transformCubit);
      when(() => context.getCameraTransform()).thenReturn(camera);
      when(() => context.getToolState())
          .thenReturn(ToolRuntimeState(handler: handler));
      when(() => context.getInputState()).thenReturn(const EditorInputState());
      when(() => context.getViewState()).thenReturn(const EditorViewState());
      when(() => context.getSettings()).thenReturn(const ButterflySettings());
      when(() => controller.settingsCubit).thenReturn(settings);
      when(() => settings.state).thenReturn(const ButterflySettings());
      when(() => context.getDocumentBloc()).thenReturn(bloc);
      when(() => context.isCtrlPressed).thenReturn(false);
      when(() => context.refresh()).thenAnswer((_) async {});
      when(() => context.refreshForegrounds()).thenAnswer((_) async {});
      List<Offset>? hitPolygon;
      when(
        () => bloc.rayCastRect(
          any(),
          rotation: any(named: 'rotation'),
          useCollection: false,
          useLayer: false,
          hitElementMode: HitElementMode.full,
        ),
      ).thenAnswer((invocation) async {
        hitPolygon = (invocation.positionalArguments.single as Rect).toPolygon(
          rotation: (invocation.namedArguments[#rotation] as double) * pi / 180,
        );
        return {};
      });

      List<RectSelectionForegroundRenderer> previews() => handler
          .createForegrounds(
            controller,
            NoteData(Archive()),
            DocumentPage(),
            DocumentInfo(),
          )
          .whereType<RectSelectionForegroundRenderer>()
          .toList();

      const first = Offset(120, 100), second = Offset(320, 240);
      for (final (start, end) in [(first, second), (second, first)]) {
        handler.onScaleStart(
          ScaleStartDetails(localFocalPoint: start),
          context,
        );
        handler.onScaleUpdate(
          ScaleUpdateDetails(localFocalPoint: end, pointerCount: 1),
          context,
        );
        final preview = previews().single;
        final expected = [
          first,
          const Offset(320, 100),
          second,
          const Offset(120, 240),
        ];
        for (var i = 0; i < expected.length; i++) {
          final point = camera.globalToLocal(preview.corners[i]);
          expect(point.dx, closeTo(expected[i].dx, 1e-7));
          expect(point.dy, closeTo(expected[i].dy, 1e-7));
        }
        await handler.onScaleEnd(ScaleEndDetails(), context);
        expect(hitPolygon, preview.corners);
        expect(previews(), isEmpty);
      }
    },
  );
}
