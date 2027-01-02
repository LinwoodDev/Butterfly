import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/editor_session.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/embed/embedding.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/renderers/foregrounds/select.dart';
import 'package:butterfly/services/asset.dart';
import 'package:butterfly/services/batch_export.dart';
import 'package:butterfly/services/document_state.dart';
import 'package:butterfly/view_painter.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_text.dart' as text;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:xml/xml.dart';

import '../helpers/mocks.dart';

Future<void> _settleBlocEvents() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

Future<Uint8List> _renderViewportPixels(
  DocumentLoadSuccess state,
  EditorController controller,
  Size size, {
  List<Renderer> foregrounds = const [],
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  ViewPainter(
    state.data,
    state.page,
    state.info,
    cameraViewport: controller.rendererCubit.state.cameraViewport,
    transform: controller.transformCubit.state,
  ).paint(canvas, size);
  ForegroundPainter(
    foregrounds,
    state.data,
    state.page,
    state.info,
    const ColorScheme.light(),
    controller.transformCubit.state,
  ).paint(canvas, size);
  final picture = recorder.endRecording();
  ui.Image? image;
  try {
    image = await picture.toImage(size.width.toInt(), size.height.toInt());
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    return data!.buffer.asUint8List();
  } finally {
    image?.dispose();
    picture.dispose();
  }
}

class _ToolEventContext extends Mock implements EventContext {}

class _SolidRectRenderer extends Renderer<ShapeElement> {
  _SolidRectRenderer(super.element, this.color, [super.layer]);

  final Color color;

  @override
  Rect get rect => Rect.fromPoints(
    Offset(element.firstPosition.x, element.firstPosition.y),
    Offset(element.secondPosition.x, element.secondPosition.y),
  );

  @override
  void build(
    Canvas canvas,
    Size size,
    NoteData document,
    DocumentPage page,
    DocumentInfo info,
    CameraTransform transform, [
    ColorScheme? colorScheme,
    bool foreground = false,
  ]) {
    canvas.drawRect(rect, Paint()..color = color);
  }
}

class _VisibleTrackingRenderer extends Renderer<PadElement> {
  int onVisibleCalls = 0;
  int onHiddenCalls = 0;
  int disposeCalls = 0;
  int buildCalls = 0;
  final List<CameraTransform> updateViewTransforms = [];
  CameraTransform? lastVisibleTransform;
  Size? lastVisibleSize;

  _VisibleTrackingRenderer(super.element, [super.layer]);

  @override
  Rect? get rect {
    final element = this.element;
    if (element is ShapeElement) {
      return Rect.fromPoints(
        Offset(element.firstPosition.x, element.firstPosition.y),
        Offset(element.secondPosition.x, element.secondPosition.y),
      );
    }
    return const Rect.fromLTWH(10, 10, 10, 10);
  }

  @override
  Future<void> onVisible(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    Size size,
  ) async {
    onVisibleCalls++;
    lastVisibleTransform = renderTransform;
    lastVisibleSize = size;
  }

  @override
  Future<void> onHidden(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    Size size,
  ) async {
    onHiddenCalls++;
  }

  @override
  void updateView(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    Size size,
  ) {
    updateViewTransforms.add(renderTransform);
  }

  @override
  void build(
    Canvas canvas,
    Size size,
    NoteData document,
    DocumentPage page,
    DocumentInfo info,
    CameraTransform transform, [
    ColorScheme? colorScheme,
    bool foreground = false,
  ]) {
    buildCalls++;
  }

  @override
  void dispose() {
    disposeCalls++;
    super.dispose();
  }
}

// Models PDF rasterization without relying on native PDF timing.
class _DelayedVisibleRenderer extends _VisibleTrackingRenderer {
  _DelayedVisibleRenderer(super.element);
  final started = Completer<void>();
  final release = Completer<void>();
  @override
  Future<void> onVisible(
    EditorController controller,
    DocumentLoaded state,
    CameraTransform transform,
    Size size,
  ) async {
    if (!started.isCompleted) {
      started.complete();
      await release.future;
    }
    await super.onVisible(controller, state, transform, size);
  }
}

class _BlockingReloadEditorController extends EditorController {
  _BlockingReloadEditorController(
    super.settingsCubit,
    super.transformCubit,
    super.viewport,
  );

  final reloadStarted = Completer<void>();
  final releaseReload = Completer<void>();

  @override
  Future<void> reload(DocumentBloc bloc, [DocumentLoaded? blocState]) async {
    if (!reloadStarted.isCompleted) {
      reloadStarted.complete();
    }
    await releaseReload.future;
  }
}

class _TrackingReloadEditorController extends EditorController {
  _TrackingReloadEditorController(
    super.settingsCubit,
    super.transformCubit,
    super.viewport, {
    super.embedding,
  });

  final reloadCompleted = Completer<void>();

  @override
  Future<void> reload(DocumentBloc bloc, [DocumentLoaded? blocState]) async {
    await super.reload(bloc, blocState);
    if (!reloadCompleted.isCompleted) {
      reloadCompleted.complete();
    }
  }
}

class _ThrowingVisibleRenderer extends Renderer<PadElement> {
  int onVisibleCalls = 0;

  _ThrowingVisibleRenderer(super.element, [super.layer]);

  @override
  Rect? get rect => const Rect.fromLTWH(10, 10, 10, 10);

  @override
  Future<void> onVisible(
    EditorController editorController,
    DocumentLoaded blocState,
    CameraTransform renderTransform,
    Size size,
  ) async {
    onVisibleCalls++;
    throw StateError('blocked');
  }

  @override
  void build(
    Canvas canvas,
    Size size,
    NoteData document,
    DocumentPage page,
    DocumentInfo info,
    CameraTransform transform, [
    ColorScheme? colorScheme,
    bool foreground = false,
  ]) {}
}

class _TrackingAssetService extends AssetService {
  int disposals = 0;
  final trimmedPage = Completer<DocumentPage>();
  @override
  Future<void> removeUnusedSources(DocumentPage page) async {
    await super.removeUnusedSources(page);
    if (!trimmedPage.isCompleted) trimmedPage.complete(page);
  }

  @override
  Future<void> dispose() async {
    disposals++;
    await super.dispose();
  }
}

class _ThrowingPdfAssetService extends AssetService {
  int pdfLoads = 0;

  @override
  Future<PdfDocument?> getPdfDocument(String source, NoteData document) async {
    pdfLoads++;
    throw StateError('blocked pdf');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockButterflyFileSystem fileSystem;
  late MockSettingsCubit settingsCubit;
  late EditorController editorController;
  late WindowCubit windowCubit;
  late DocumentBloc bloc;

  setUpAll(() {
    registerFallbackValue(const AssetLocation(path: 'fallback.bfly'));
  });

  setUp(() {
    fileSystem = MockButterflyFileSystem();
    settingsCubit = fileSystem.settingsCubit as MockSettingsCubit;

    when(() => settingsCubit.state)
        .thenReturn(const ButterflySettings(autosave: false));
    when(() => settingsCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsCubit.addRecentHistory(any())).thenAnswer((_) async {});

    editorController = EditorController(
      settingsCubit,
      TransformCubit(1, settings: settingsCubit),
      CameraViewport.unbaked(),
    );
    windowCubit = WindowCubit(fullScreen: false);

    var data = NoteData(Archive());
    const firstPage = DocumentPage(
      layers: [DocumentLayer(id: 'first-page-layer')],
    );
    const secondPage = DocumentPage(
      layers: [DocumentLayer(id: 'second-page-layer')],
    );

    final (firstData, _) = data.setPage(firstPage, 'Page 1');
    data = firstData;
    final (secondData, secondPageName) = data.setPage(secondPage, 'Page 2');
    data = secondData;

    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      secondPage,
      secondPageName,
    );
  });

  tearDown(() async {
    if (!bloc.isClosed) {
      await bloc.close();
    }
    if (!editorController.isClosed) {
      await editorController.close();
    }
    if (!windowCubit.isClosed) {
      await windowCubit.close();
    }
  });

  test('empty undo and redo history does not reload the viewport', () async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(bloc.canUndo, isFalse);
    expect(bloc.canRedo, isFalse);

    final viewportChanges = <CameraViewport>[];
    final subscription = editorController.rendererCubit.stream.listen(
      (state) => viewportChanges.add(state.cameraViewport),
    );
    addTearDown(subscription.cancel);

    bloc.sendUndo();
    bloc.sendRedo();
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(viewportChanges, isEmpty);
  });

  test('rectangle ray casts rotate around their center and preserve spacer queries', () async {
    bloc.add(
      ElementsCreated([
        ShapeElement(
          id: 'vertical',
          firstPosition: const Point(-2, 28),
          secondPosition: const Point(2, 32),
        ),
        ShapeElement(
          id: 'horizontal',
          firstPosition: const Point(28, -2),
          secondPosition: const Point(32, 2),
        ),
      ]),
    );
    await _settleBlocEvents();
    const selection = Rect.fromLTWH(-40, -10, 80, 20);
    expect((await bloc.rayCastRect(selection, rotation: 90)).map((e) => e.id), [
      'vertical',
    ]);
    expect((await bloc.rayCastRect(selection)).map((e) => e.id), [
      'horizontal',
    ]);
    expect(
      (await bloc.rayCastRect(
        const Rect.fromLTRB(
          10,
          -double.infinity,
          double.infinity,
          double.infinity,
        ),
      )).map((e) => e.id),
      ['horizontal'],
    );
    expect((await bloc.rayCast(const Offset(0, 30), 0)).map((e) => e.id), [
      'vertical',
    ]);
  });

  test('clicking overlapping elements selects the frontmost one', () async {
    bloc.add(
      ElementsCreated([
        ShapeElement(
          id: 'back',
          firstPosition: const Point(50, 50),
          secondPosition: const Point(150, 150),
        ),
        ShapeElement(
          id: 'front',
          firstPosition: const Point(75, 75),
          secondPosition: const Point(125, 125),
        ),
      ]),
    );
    await _settleBlocEvents();

    final context = _ToolEventContext();
    final camera = editorController.transformCubit.state;
    when(() => context.getDocumentBloc()).thenReturn(bloc);
    when(() => context.getCameraTransform()).thenReturn(camera);
    when(() => context.getViewState()).thenReturn(const EditorViewState());
    when(() => context.getSettings()).thenReturn(const ButterflySettings());
    when(() => context.isCtrlPressed).thenReturn(false);
    when(() => context.refresh()).thenAnswer((_) async {});

    Future<Rect?> selectAtOverlap() async {
      final handler = SelectHandler(SelectTool());
      handler.onTapUp(
        TapUpDetails(
          localPosition: camera.globalToLocal(const Offset(100, 100)),
          kind: PointerDeviceKind.mouse,
        ),
        context,
      );
      await _settleBlocEvents();
      return handler.getSelectionRect();
    }

    expect(
      await selectAtOverlap(),
      editorController.rendererCubit.renderers.last.expandedRect,
    );

    bloc.add(const ElementsArranged(Arrangement.front, ['back']));
    await _settleBlocEvents();
    final renderers = editorController.rendererCubit.renderers;
    expect(renderers.last.id, 'back');
    expect(await selectAtOverlap(), renderers.last.expandedRect);
  });

  test(
    'arranging a selection preserves its order and layer boundaries',
    () async {
      final shape = ShapeElement(
        firstPosition: const Point(20, 20),
        secondPosition: const Point(60, 60),
      );
      bloc.add(
        ElementsCreated([
          for (final id in ['a', 'b', 'c']) shape.copyWith(id: id),
        ]),
      );
      await _settleBlocEvents();
      bloc.add(const LayerCreated(id: 'top'));
      await _settleBlocEvents();
      bloc.add(ElementsCreated([shape.copyWith(id: 'd')], layer: 'top'));
      await _settleBlocEvents();

      Future<void> arrange(
        Arrangement action,
        List<String> ids,
        String order,
      ) async {
        bloc.add(ElementsArranged(action, ids));
        await _settleBlocEvents();
        expect(bloc.state.page!.content.map((e) => e.id).join(), order);
        expect(
          editorController.rendererCubit.renderers.map((r) => r.id).join(),
          order,
        );
      }

      await arrange(.back, ['b', 'c'], 'bcad');
      await arrange(.front, ['c', 'b'], 'abcd');
      await arrange(.forward, ['c'], 'abcd');
      await arrange(.backward, ['b', 'c'], 'bcad');
    },
  );

  test(
    'issue #1424: bringing a moved element to front keeps its new position',
    () async {
      final back = ShapeElement(
        id: 'back',
        firstPosition: const Point(20, 20),
        secondPosition: const Point(60, 60),
      );
      final front = back.copyWith(id: 'front');
      final moved = back.copyWith(
        firstPosition: const Point(100, 20),
        secondPosition: const Point(140, 60),
      );
      bloc.add(ElementsCreated([back, front]));
      await _settleBlocEvents();

      // SelectHandler submits these together when bringMovedElementsToFront is on.
      bloc
        ..add(const ElementsArranged(Arrangement.front, ['back']))
        ..add(
          ElementsChanged({
            'back': [moved],
          }),
        );
      await _settleBlocEvents();

      expect((bloc.state as DocumentLoadSuccess).page.layers.single.content, [
        front,
        moved,
      ]);
      expect(editorController.rendererCubit.renderers.map((r) => r.element), [
        front,
        moved,
      ]);
    },
  );

  test(
    'issue #1374 and #1405: moving an element keeps both layers visible',
    () async {
      const size = Size(200, 200);
      final element = ShapeElement(
        id: 'moved',
        firstPosition: const Point(20, 20),
        secondPosition: const Point(60, 60),
        property: const ShapeProperty(
          strokeWidth: 0,
          shape: RectangleShape(
            fillPaint: ElementPaint.solid(color: SRGBColor(0xFFF44336)),
          ),
        ),
      );
      final controller = editorController;
      final cubit = controller.rendererCubit;
      final toolCubit = controller.toolCubit;
      final handler = SelectHandler(SelectTool());
      await toolCubit.changeTool(
        controller,
        bloc,
        handler: handler,
        allowBake: false,
      );
      final stationary = element.copyWith(
        id: 'stationary',
        firstPosition: const Point(20, 100),
        secondPosition: const Point(60, 140),
      );
      bloc.add(ElementsCreated([stationary]));
      await _settleBlocEvents();
      bloc
        ..add(const LayerCreated(id: 'top'))
        ..add(const CurrentLayerChanged('top'));
      await _settleBlocEvents();
      bloc.add(ElementsCreated([element]));
      await _settleBlocEvents();
      await cubit.bake(
        controller,
        bloc.state as DocumentLoadSuccess,
        viewportSize: size,
        reset: true,
      );
      final context = _ToolEventContext();
      final transform = controller.transformCubit.state;
      when(() => context.getDocumentBloc()).thenReturn(bloc);
      when(() => context.getCameraTransform()).thenReturn(transform);
      when(() => context.getToolState()).thenAnswer((_) => toolCubit.state);
      when(() => context.getViewState()).thenReturn(const EditorViewState());
      when(() => context.isShiftPressed).thenReturn(false);
      when(() => context.isAltPressed).thenReturn(false);
      when(() => context.viewportSize).thenReturn(size);
      when(() => context.refreshForegrounds())
          .thenAnswer((_) => bloc.refreshForegrounds());

      const start = Offset(40, 40);
      const destination = Offset(120, 40);
      Future<List<int>> pixelAt(Offset position) async {
        final state = bloc.state as DocumentLoadSuccess;
        final bytes = await _renderViewportPixels(
          state,
          controller,
          size,
          foregrounds: toolCubit.state.foregrounds
              .whereType<ShapeRenderer>()
              .toList(),
        );
        final point = transform.globalToLocal(position);
        final index =
            (point.dy.toInt() * size.width.toInt() + point.dx.toInt()) * 4;
        return bytes.sublist(index, index + 4);
      }

      const red = [244, 67, 54, 255];
      const white = [255, 255, 255, 255];
      const stationaryCenter = Offset(40, 120);
      expect(await pixelAt(stationaryCenter), red);

      Renderer<PadElement> moved() =>
          cubit.renderers.singleWhere((e) => e.id == element.id);
      handler.transform(bloc, null, next: [moved()], position: start);
      await bloc.refresh();
      await cubit.bakeLock.synchronized(() async {});
      expect(cubit.state.cameraViewport.baked, isTrue);
      expect(
        cubit.state.cameraViewport.rendererStates[element.id],
        RendererState.hidden,
      );
      handler.onScaleUpdate(
        ScaleUpdateDetails(
          localFocalPoint: transform.globalToLocal(destination),
          pointerCount: 1,
        ),
        context,
      );
      await bloc.refreshForegrounds();

      expect(await pixelAt(destination), red);
      expect(await pixelAt(stationaryCenter), red);
      await cubit.bakeLock.synchronized(() async {
        await handler.onScaleEnd(ScaleEndDetails(), context);
        await _settleBlocEvents();
        expect((moved().element as ShapeElement).firstPosition.x, 100);
        expect(await pixelAt(destination), red);
        expect(await pixelAt(stationaryCenter), red);
        expect(await pixelAt(start), white);
      });
      await cubit.bakeLock.synchronized(() async {});
      expect(cubit.state.cameraViewport.baked, isTrue);
      expect(toolCubit.state.foregrounds.whereType<ShapeRenderer>(), isEmpty);
      expect(await pixelAt(destination), red);
      expect(await pixelAt(stationaryCenter), red);
    },
  );

  test(
    'spacer moves the viewport-facing side along its rotated axis',
    () async {
      editorController.transformCubit
        ..zoom(2)
        ..rotate(pi / 3);
      final camera = editorController.transformCubit.state;
      bloc.add(
        ElementsCreated([
          orientCreatedElement(
            ShapeElement(
              id: 'right',
              firstPosition: const Point(90, 40),
              secondPosition: const Point(110, 60),
            ),
            camera.rotation,
          ),
          orientCreatedElement(
            ShapeElement(
              id: 'left',
              firstPosition: const Point(-10, 40),
              secondPosition: const Point(10, 60),
            ),
            camera.rotation,
          ),
        ]),
      );
      await _settleBlocEvents();
      final context = _ToolEventContext();
      when(() => context.getCameraTransform()).thenReturn(camera);
      when(() => context.getDocumentBloc()).thenReturn(bloc);
      when(() => context.getEditorController()).thenReturn(editorController);
      when(() => context.getViewState()).thenReturn(const EditorViewState());
      when(() => context.refresh()).thenAnswer((_) async {});
      when(() => context.refreshForegrounds()).thenAnswer((_) async {});
      final handler = SpacerHandler(SpacerTool(axis: Axis2D.horizontal));
      handler.onScaleStart(
        ScaleStartDetails(localFocalPoint: const Offset(100, 100)),
        context,
      );
      handler.onScaleUpdate(
        ScaleUpdateDetails(
          localFocalPoint: const Offset(140, 110),
          pointerCount: 1,
        ),
        context,
      );
      await handler.onScaleEnd(ScaleEndDetails(), context);
      await _settleBlocEvents();
      for (final renderer in editorController.rendererCubit.renderers) {
        final center = camera.globalToLocal(renderer.rect!.center);
        expect(center.dx, closeTo(renderer.id == 'right' ? 240 : 0, 1e-6));
        expect(center.dy, closeTo(100, 1e-6));
      }
    },
  );

  test(
    'spacer moves text outside the current collection when unlocked',
    () async {
      editorController.transformCubit
        ..zoom(2)
        ..rotate(pi / 3);
      final camera = editorController.transformCubit.state;
      final documentPosition = camera.localToGlobal(const Offset(240, 100));
      final element = TextElement(
        id: 'text',
        position: Point(documentPosition.dx, documentPosition.dy),
        rotation: 25,
        area: const text.TextArea(
          paragraph: text.TextParagraph(
            textSpans: [text.TextSpan(text: 'Text')],
          ),
        ),
      );
      bloc.add(ElementsCreated([element]));
      bloc.add(const CurrentCollectionChanged('active'));
      await _settleBlocEvents();
      final originalPosition = Offset(element.position.x, element.position.y);
      final context = _ToolEventContext();
      when(() => context.getCameraTransform()).thenReturn(camera);
      when(() => context.getDocumentBloc()).thenReturn(bloc);
      when(() => context.getEditorController()).thenReturn(editorController);
      when(() => context.getViewState()).thenReturn(const EditorViewState());
      when(() => context.refresh()).thenAnswer((_) async {});
      final foregroundsRefreshed = Completer<void>();
      when(() => context.refreshForegrounds()).thenAnswer((_) async {
        if (!foregroundsRefreshed.isCompleted) foregroundsRefreshed.complete();
      });
      final handler = SpacerHandler(SpacerTool(axis: Axis2D.horizontal));
      handler.onScaleStart(
        ScaleStartDetails(localFocalPoint: const Offset(100, 100)),
        context,
      );
      handler.onScaleUpdate(
        ScaleUpdateDetails(
          localFocalPoint: const Offset(140, 100),
          pointerCount: 1,
        ),
        context,
      );
      await foregroundsRefreshed.future;
      final state = bloc.state as DocumentLoadSuccess;
      final preview = handler
          .createForegrounds(
            editorController,
            state.data,
            state.page,
            state.info,
          )
          .map((renderer) => renderer.element)
          .whereType<TextElement>()
          .single;
      expect(
        Offset(preview.position.x, preview.position.y),
        offsetMoreOrLessEquals(
          originalPosition + camera.localToGlobalDelta(const Offset(40, 0)),
        ),
      );
      await handler.onScaleEnd(ScaleEndDetails(), context);
      await _settleBlocEvents();
      final result =
          editorController.rendererCubit.renderers.single.element
              as TextElement;
      expect(
        Offset(result.position.x, result.position.y),
        offsetMoreOrLessEquals(
          originalPosition + camera.localToGlobalDelta(const Offset(40, 0)),
        ),
      );
    },
  );

  test(
    'selection handles resize along viewport axes with the opposite edge fixed',
    () async {
      editorController.transformCubit
        ..zoom(2)
        ..rotate(pi / 3);
      final camera = editorController.transformCubit.state;
      bloc.add(
        ElementsCreated([
          orientCreatedElement(
            ShapeElement(
              id: 'selected',
              firstPosition: const Point(50, 50),
              secondPosition: const Point(150, 100),
            ),
            camera.rotation,
          ),
        ]),
      );
      await _settleBlocEvents();
      final context = _ToolEventContext();
      final handler = SelectHandler(SelectTool());
      when(() => context.getCameraTransform()).thenReturn(camera);
      when(() => context.viewportSize).thenReturn(const Size(800, 600));
      when(() => context.getDocumentBloc()).thenReturn(bloc);
      when(() => context.getToolState())
          .thenReturn(ToolRuntimeState(handler: handler));
      when(() => context.getInputState()).thenReturn(const EditorInputState());
      when(() => context.getViewState()).thenReturn(const EditorViewState());
      when(() => context.getSettings()).thenReturn(const ButterflySettings());
      when(() => context.isShiftPressed).thenReturn(false);
      when(() => context.isAltPressed).thenReturn(false);
      when(() => context.refresh()).thenAnswer((_) async {});
      when(() => context.refreshForegrounds()).thenAnswer((_) async {});
      handler.selectAll(bloc);
      final state = bloc.state as DocumentLoadSuccess;
      final box = handler
          .createForegrounds(
            editorController,
            state.data,
            state.page,
            state.info,
          )
          .whereType<RectSelectionForegroundRenderer>()
          .single;
      final corners = box.corners.map(camera.globalToLocal).toList();
      expect(corners[0].dx, closeTo(100, 1e-6));
      expect(corners[0].dy, closeTo(100, 1e-6));
      expect(corners[1].dy, closeTo(corners[0].dy, 1e-6));
      handler.onScaleStart(
        ScaleStartDetails(localFocalPoint: const Offset(300, 150)),
        context,
      );
      handler.onScaleUpdate(
        ScaleUpdateDetails(
          localFocalPoint: const Offset(360, 150),
          pointerCount: 1,
        ),
        context,
      );
      await handler.onScaleEnd(ScaleEndDetails(), context);
      await _settleBlocEvents();
      final result = editorController.rendererCubit.renderers.single;
      final points = [
        result.rect!.topLeft,
        result.rect!.bottomRight,
      ].map(result.transformPoint).map(camera.globalToLocal).toList();
      expect(points[0].dx, closeTo(100, 1e-6));
      expect(points[0].dy, closeTo(100, 1e-6));
      expect(points[1].dx, closeTo(360, 1e-6));
      expect(points[1].dy, closeTo(200, 1e-6));
    },
  );

  test(
    'resizing a label keeps the canvas renderer alive until replacement',
    () async {
      final controller = editorController;
      final handler = SelectHandler(SelectTool());
      await controller.toolCubit.changeTool(
        controller,
        bloc,
        handler: handler,
        allowBake: false,
      );
      bloc.add(
        ElementsCreated([
          TextElement(
            id: 'label',
            position: const Point(20, 20),
            area: const text.TextArea(
              paragraph: text.TextParagraph(
                textSpans: [text.TextSpan(text: 'Label')],
              ),
            ),
          ),
        ]),
      );
      await _settleBlocEvents();
      final original =
          controller.rendererCubit.renderers.single as TextRenderer;
      final camera = controller.transformCubit.state;
      final start = original.rect.bottomRight;
      final context = _ToolEventContext();
      when(() => context.getDocumentBloc()).thenReturn(bloc);
      when(() => context.getCameraTransform()).thenReturn(camera);
      when(() => context.getToolState())
          .thenAnswer((_) => controller.toolCubit.state);
      when(() => context.getViewState()).thenReturn(const EditorViewState());
      when(() => context.isShiftPressed).thenReturn(false);
      when(() => context.isAltPressed).thenReturn(false);
      when(() => context.viewportSize).thenReturn(const Size(200, 200));
      when(() => context.refreshForegrounds())
          .thenAnswer((_) => bloc.refreshForegrounds());

      handler.transform(
        bloc,
        SelectionTransformCorner.bottomRight,
        next: [original],
        position: start,
      );
      await bloc.refresh();
      final size = original.rect.size;
      handler.onScaleUpdate(
        ScaleUpdateDetails(
          localFocalPoint: camera.globalToLocal(
            start + Offset(size.width, size.height),
          ),
          pointerCount: 1,
        ),
        context,
      );
      await bloc.refreshForegrounds();
      expect(original.span?.toPlainText(), 'Label');
      await handler.onScaleEnd(ScaleEndDetails(), context);
      await _settleBlocEvents();

      final resized = controller.rendererCubit.renderers.single as TextRenderer;
      expect(original.span, isNull);
      expect(resized.element.scale, closeTo(2, 1e-6));
      expect(resized.span?.toPlainText(), 'Label');
    },
  );

  test(
    'memory pressure drops the baked image and preserves live strokes',
    () async {
      final state = bloc.state as DocumentLoadSuccess;
      final cubit = editorController.rendererCubit;
      final stroke = _SolidRectRenderer(
        ShapeElement(
          firstPosition: const Point(20, 40),
          secondPosition: const Point(80, 60),
        ),
        const Color(0xff00b8cc),
        state.currentLayer,
      );
      cubit.setViewport(CameraViewport.unbaked(unbakedElements: [stroke]));
      await cubit.bake(
        editorController,
        state,
        viewportSize: const Size(100, 100),
      );
      final cache = cubit.state.cameraViewport.image!;
      await cubit.trimMemory();
      expect(cache.debugDisposed, isTrue);
      expect(cubit.state.cameraViewport.visibleUnbakedElements, [stroke]);
      await cubit.bake(editorController, state, reset: true);
      expect(cubit.state.cameraViewport.image, isNotNull);
    },
  );

  test('zooming out exposes the full stroke before rebaking', () async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        autosave: false,
        renderResolution: RenderResolution.performance,
      ),
    );
    const size = Size(100, 100);
    final state = bloc.state as DocumentLoadSuccess;
    final cubit = editorController.rendererCubit;
    final stroke = _SolidRectRenderer(
      ShapeElement(
        firstPosition: const Point(20, 40),
        secondPosition: const Point(80, 60),
      ),
      const Color(0xff00b8cc),
      state.currentLayer,
    );
    cubit.setViewport(CameraViewport.unbaked(unbakedElements: [stroke]));
    final transform = editorController.transformCubit;
    transform.teleport(const Offset(50, 0), 1);
    await cubit.bake(editorController, state, viewportSize: size);
    final cache = cubit.state.cameraViewport.image;
    expect(cache, isNotNull);

    transform.teleport(const Offset(52, 0), 1);
    await cubit.updateVisibleElements(editorController, bloc);
    expect(cubit.state.cameraViewport.image, same(cache));

    transform.teleport(const Offset(25, 0), 0.8);
    await cubit.updateVisibleElements(editorController, bloc);
    cubit.cancelDelayedBake();
    expect(cubit.state.cameraViewport.baked, isFalse);
    final pixels = await _renderViewportPixels(state, editorController, size);
    expect(pixels[(40 * 100 + 8) * 4], 0);
    expect(pixels[(40 * 100 + 30) * 4], 0);

    await cubit.bake(editorController, state, viewportSize: size);
    expect(cubit.state.cameraViewport.image, isNotNull);
  });

  test('slow visibility update cannot discard a new stroke', () async {
    final renderer = _DelayedVisibleRenderer(ShapeElement(id: 'pdf'));
    final cubit = editorController.rendererCubit;
    cubit.setViewport(
      CameraViewport.unbaked(
        unbakedElements: [renderer],
        width: 100,
        height: 100,
        viewportSize: const Size(100, 100),
      ),
    );
    final updating = cubit.updateVisibleElements(editorController, bloc);
    await renderer.started.future;
    final stroke = _VisibleTrackingRenderer(PenElement(id: 'stroke'));
    final adding = cubit.addUnbaked(
      editorController,
      bloc.state as DocumentLoaded,
      [stroke],
    );
    await adding;
    renderer.release.complete();
    await updating;
    cubit.cancelDelayedBake();
    expect(cubit.renderers, contains(stroke));
    expect(cubit.state.cameraViewport.visibleUnbakedElements, contains(stroke));
  });

  test('slow initialization cannot replace a newer camera cache', () async {
    final renderer = _DelayedVisibleRenderer(ShapeElement(id: 'pdf'));
    final cubit = editorController.rendererCubit;
    final adding = cubit.addUnbaked(
      editorController,
      bloc.state as DocumentLoaded,
      [renderer],
      [renderer],
    );
    await renderer.started.future;
    final movedViewport = cubit.state.cameraViewport.copyWith(x: 40, y: 20);
    cubit.setViewport(movedViewport);
    renderer.release.complete();
    await adding;
    expect(cubit.state.cameraViewport, same(movedViewport));
  });

  test(
    'initial bake exposes content before slow PDF rendering finishes',
    () async {
      final renderer = _DelayedVisibleRenderer(ShapeElement(id: 'pdf'));
      final cubit = editorController.rendererCubit;
      cubit.setViewport(CameraViewport.unbaked(unbakedElements: [renderer]));
      final baking = cubit.bake(
        editorController,
        bloc.state as DocumentLoaded,
        viewportSize: const Size(100, 100),
      );
      await renderer.started.future;
      try {
        expect(
          cubit.state.cameraViewport.visibleUnbakedElements,
          contains(renderer),
        );
        expect(cubit.state.cameraViewport.viewportSize, const Size(100, 100));
      } finally {
        renderer.release.complete();
        await baking;
      }
      expect(cubit.state.cameraViewport.baked, isTrue);
    },
  );

  test(
    'visible loading batch repaints once after all elements finish',
    () async {
      final slow = _DelayedVisibleRenderer(ShapeElement(id: 'slow'));
      final ready = _VisibleTrackingRenderer(ShapeElement(id: 'ready'));
      final cubit = editorController.rendererCubit;
      var repaints = 0;
      void onRepaint() => repaints++;
      cubit.repaint.addListener(onRepaint);
      final updating = cubit.updateOnVisible(
        editorController,
        CameraViewport.unbaked(visibleElements: [slow, ready]),
        bloc.state as DocumentLoaded,
      );
      await slow.started.future;
      await _settleBlocEvents();
      expect(repaints, 0);
      slow.release.complete();
      await updating;
      expect(repaints, 1);
      cubit.repaint.removeListener(onRepaint);
    },
  );

  test('empty initial viewport skips image rasterization', () async {
    await editorController.rendererCubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      viewportSize: const Size(800, 600),
      pixelRatio: 2,
      reset: true,
    );

    final viewport = editorController.rendererCubit.state.cameraViewport;
    expect(viewport, isA<CameraViewportUnbaked>());
    expect(viewport.image, isNull);
    expect(viewport.belowLayerImage, isNull);
    expect(viewport.aboveLayerImage, isNull);
    expect(viewport.viewportSize, const Size(800, 600));
  });

  test(
    'direct rendering preserves visible elements during initial measurement',
    () async {
      await bloc.close();
      await editorController.close();

      final element = ShapeElement(
        id: 'visible-renderer',
        firstPosition: const Point(10, 10),
        secondPosition: const Point(20, 20),
      );
      final renderer = _VisibleTrackingRenderer(element, 'layer');
      final page = DocumentPage(
        layers: [
          DocumentLayer(id: 'layer', content: [element]),
        ],
      );
      var data = NoteData(Archive());
      final (newData, pageName) = data.setPage(page, 'Page');
      data = newData;
      editorController = EditorController(
        settingsCubit,
        TransformCubit(1),
        CameraViewport.unbaked(
          unbakedElements: [renderer],
          visibleElements: [renderer],
          visibleUnbakedElements: [renderer],
        ),
      );
      bloc = DocumentBloc(
        fileSystem,
        editorController,
        windowCubit,
        data,
        const AssetLocation(path: 'test-note.bfly'),
        null,
        page,
        pageName,
      );
      editorController.rendererCubit.enableDirectRendering();

      await editorController.rendererCubit.bake(
        editorController,
        bloc.state as DocumentLoadSuccess,
        viewportSize: const Size(800, 600),
        pixelRatio: 2,
        reset: true,
      );

      final viewport = editorController.rendererCubit.state.cameraViewport;
      expect(viewport, isA<CameraViewportUnbaked>());
      expect(viewport.visibleElements, [renderer]);
      expect(viewport.visibleUnbakedElements, [renderer]);
      expect(viewport.image, isNull);
      expect(viewport.viewportSize, const Size(800, 600));
    },
  );

  test('initial tool setup does not queue another viewport bake', () async {
    await bloc.close();
    await editorController.close();

    final element = ShapeElement(
      id: 'initial-renderer',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final renderer = _VisibleTrackingRenderer(element, 'layer');
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [element]),
      ],
    );
    var data = NoteData(Archive());
    final (newData, pageName) = data.setPage(page, 'Page');
    data = newData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: [renderer],
        visibleElements: [renderer],
        visibleUnbakedElements: [renderer],
        width: 100,
        height: 100,
        viewportSize: const Size(100, 100),
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );

    await bloc.load();

    expect(
      editorController.rendererCubit.state.cameraViewport,
      isA<CameraViewportUnbaked>(),
    );
    expect(renderer.buildCalls, 0);
  });

  test(
    'renaming non-active page keeps active page and preserves page contents',
    () async {
      final initialState = bloc.state as DocumentLoadSuccess;
      final pages = initialState.data.getPages(true);
      final firstPageName = pages.firstWhere(
        (name) => name.endsWith('.Page 1'),
      );
      final secondPageName = pages.firstWhere(
        (name) => name.endsWith('.Page 2'),
      );

      expect(initialState.pageName, secondPageName);
      expect(initialState.page.layers.first.id, 'second-page-layer');

      bloc.add(PageRenamed(firstPageName, 'Renamed Page 1'));
      await _settleBlocEvents();

      final renamedState = bloc.state as DocumentLoadSuccess;
      expect(renamedState.pageName, secondPageName);
      expect(renamedState.page.layers.first.id, 'second-page-layer');

      final renamedPage = renamedState.data.getPage('Renamed Page 1');
      expect(renamedPage, isNotNull);
      expect(renamedPage!.layers.first.id, 'first-page-layer');

      bloc.add(const PageChanged('Renamed Page 1'));
      await _settleBlocEvents();

      final changedState = bloc.state as DocumentLoadSuccess;
      expect(changedState.page.layers.first.id, 'first-page-layer');
      expect(
        changedState.data.getPage('Page 2')?.layers.first.id,
        'second-page-layer',
      );
    },
  );

  test('force saving an already saved document does not write again', () async {
    expect(editorController.saveCubit.state.saved, SaveState.saved);

    final location = await editorController.saveCubit.save(
      bloc,
      editorController.networkingService,
      force: true,
    );

    expect(location, const AssetLocation(path: 'test-note.bfly'));
    expect(editorController.saveCubit.state.saved, SaveState.saved);
  });

  test('duplicating area adds it to selected pages', () async {
    final initialState = bloc.state as DocumentLoadSuccess;
    final pages = initialState.data.getPages(true);
    final firstPageName = pages.firstWhere((name) => name.endsWith('.Page 1'));
    final secondPageName = pages.firstWhere((name) => name.endsWith('.Page 2'));
    const area = Area(
      name: 'Shared area',
      width: 100,
      height: 80,
      position: Point(10, 20),
    );

    bloc.add(AreasDuplicated(area, ['Page 1', secondPageName]));
    await _settleBlocEvents();

    final state = bloc.state as DocumentLoadSuccess;
    expect(state.pageName, secondPageName);
    expect(state.page.areas, [area]);
    expect(state.data.getPage(firstPageName)?.areas, [area]);
    expect(state.data.getPage(secondPageName)?.areas, [area]);
  });

  test('removing areas can target multiple pages', () async {
    final initialState = bloc.state as DocumentLoadSuccess;
    final pages = initialState.data.getPages(true);
    final firstPageName = pages.firstWhere((name) => name.endsWith('.Page 1'));
    final secondPageName = pages.firstWhere((name) => name.endsWith('.Page 2'));
    const area = Area(
      name: 'Shared area',
      width: 100,
      height: 80,
      position: Point(10, 20),
    );

    bloc.add(AreasDuplicated(area, ['Page 1', secondPageName]));
    await _settleBlocEvents();
    bloc.add(
      AreasRemoved([
        AreaPreset(page: firstPageName, name: area.name),
        AreaPreset(page: secondPageName, name: area.name),
      ]),
    );
    await _settleBlocEvents();

    final state = bloc.state as DocumentLoadSuccess;
    expect(state.data.getPage(firstPageName)?.areas, isEmpty);
    expect(state.data.getPage(secondPageName)?.areas, isEmpty);
    expect(state.page.areas, isEmpty);
  });

  test('unmatched single tool change does not overwrite active tool', () async {
    final activeTool = PenTool(id: 'active-tool');
    final otherTool = PenTool(id: 'other-tool');

    bloc.add(ToolsReplaced([activeTool, otherTool]));
    await _settleBlocEvents();
    editorController.toolCubit.setIndex(0);

    bloc.add(
      ToolsChanged([PenTool(property: const PenProperty(strokeWidth: 12))]),
    );
    await _settleBlocEvents();

    final state = bloc.state as DocumentLoadSuccess;
    final active = state.info.tools[0] as PenTool;
    final other = state.info.tools[1] as PenTool;
    expect(active.id, 'active-tool');
    expect(active.property.strokeWidth, 5);
    expect(other.id, 'other-tool');
    expect(other.property.strokeWidth, 5);
  });

  test('replacing toolbar synchronizes the active tool handler', () async {
    final initialPen = PenTool(
      id: 'initial-pen',
      property: const PenProperty(thinning: 0.4),
    );
    await editorController.toolCubit.changeTool(
      editorController,
      bloc,
      index: 0,
      handler: PenHandler(initialPen),
      allowBake: false,
    );

    final replacementPen = PenTool(
      id: 'replacement-pen',
      property: const PenProperty(thinning: 0),
    );
    final handlerUpdated = editorController.toolCubit.stream.firstWhere(
      (state) =>
          state.index == 0 &&
          state.handler.data is PenTool &&
          (state.handler.data as PenTool).id == replacementPen.id,
    );
    bloc.add(ToolsReplaced([replacementPen]));
    await handlerUpdated.timeout(const Duration(seconds: 1));

    final state = bloc.state as DocumentLoadSuccess;
    final documentPen = state.info.tools.single as PenTool;
    final handlerPen = editorController.toolCubit.state.handler.data as PenTool;
    expect(documentPen.property.thinning, 0);
    expect(handlerPen, same(documentPen));
    expect(handlerPen.property.thinning, 0);
    expect(editorController.toolCubit.state.index, 0);
  });

  test('ruler runtime survives toggling and property updates', () async {
    final rulerTool = RulerTool(id: 'ruler');
    bloc.add(ToolsReplaced([HandTool(id: 'hand'), rulerTool]));
    await _settleBlocEvents();

    final ruler = await editorController.toolCubit.enableHandler(
      editorController,
      bloc,
      1,
    ) as RulerHandler;
    ruler.setPosition(const Offset(24, 48));
    ruler.setRotation(87);

    await editorController.toolCubit.toggleHandler(editorController, bloc, 1);
    final restored = await editorController.toolCubit.toggleHandler(
      editorController,
      bloc,
      1,
    ) as RulerHandler;
    expect(restored, same(ruler));
    expect(restored.position, const Offset(24, 48));
    expect(restored.rotation, 87);

    const background = SRGBColor(0xFF123456);
    const foreground = SRGBColor(0xFFABCDEF);
    final handlerUpdated = editorController.toolCubit.stream.firstWhere(
      (state) =>
          (state.toggleableHandlers[1]?.data as RulerTool?)?.color ==
          background,
    );
    bloc.add(
      ToolsChanged([
        rulerTool.copyWith(
          color: background,
          foreground: foreground,
          size: 150,
        ),
      ]),
    );
    await handlerUpdated;

    final updated =
        editorController.toolCubit.state.toggleableHandlers[1] as RulerHandler;
    expect(updated, same(ruler));
    expect(updated.position, const Offset(24, 48));
    expect(updated.rotation, 87);
    expect(updated.data.color, background);
    expect(updated.data.foreground, foreground);
    expect(updated.data.size, 150);
    final rendered =
        editorController.toolCubit.state.toggleableForegrounds[1]!.single
            as RulerRenderer;
    expect(rendered.element, same(updated.data));
    expect(rendered.position, const Offset(24, 48));
    expect(rendered.rulerRotation, 87);

    await editorController.toolCubit.toggleHandler(editorController, bloc, 1);
    bloc.add(const ToolsRemoved(['ruler']));
    await _settleBlocEvents();
    bloc.add(ToolCreated(RulerTool(id: 'ruler')));
    await _settleBlocEvents();
    final recreated = await editorController.toolCubit.enableHandler(
      editorController,
      bloc,
      1,
    ) as RulerHandler;
    expect(recreated, isNot(same(ruler)));
    expect(recreated.position, Offset.zero);
    expect(recreated.rotation, 0);
  });

  test('reset state change waits for reload to finish', () async {
    await bloc.close();
    await editorController.close();

    final firstElement = ShapeElement(
      id: 'first-page-element',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final secondElement = ShapeElement(
      id: 'second-page-element',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final firstPage = DocumentPage(
      layers: [
        DocumentLayer(id: 'first-page-layer', content: [firstElement]),
      ],
    );
    final secondPage = DocumentPage(
      layers: [
        DocumentLayer(id: 'second-page-layer', content: [secondElement]),
      ],
    );

    var data = NoteData(Archive());
    final (firstData, firstPageName) = data.setPage(firstPage, 'Page 1');
    data = firstData;
    final (secondData, secondPageName) = data.setPage(secondPage, 'Page 2');
    data = secondData;
    final secondRenderer = Renderer.fromInstance(secondElement);
    final blockingCubit = _BlockingReloadEditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: [secondRenderer],
        visibleElements: [secondRenderer],
        visibleUnbakedElements: [secondRenderer],
        width: 100,
        height: 100,
      ),
    );
    editorController = blockingCubit;
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      secondPage,
      secondPageName,
    );

    expect(firstPageName, isNot(secondPageName));

    var stateChangedCompleted = false;
    final stateChangedFuture = blockingCubit
        .stateChanged(bloc.state as DocumentLoadSuccess, bloc, reset: true)
        .then((_) {
          stateChangedCompleted = true;
        });
    await blockingCubit.reloadStarted.future;

    await Future<void>.delayed(Duration.zero);

    expect(stateChangedCompleted, isFalse);

    blockingCubit.releaseReload.complete();
    await stateChangedFuture;
    expect(stateChangedCompleted, isTrue);
  });

  test('current index close disposes initially loaded renderers', () async {
    await bloc.close();
    await editorController.close();

    final element = ShapeElement(
      id: 'initial-renderer',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final renderer = _VisibleTrackingRenderer(element, 'layer');
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [element]),
      ],
    );
    var data = NoteData(Archive());
    final (newData, pageName) = data.setPage(page, 'Page');
    data = newData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: [renderer],
        visibleElements: [renderer],
        visibleUnbakedElements: [renderer],
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );

    await bloc.load();
    expect(editorController.rendererCubit.renderers, contains(same(renderer)));

    await editorController.close();
    expect(renderer.disposeCalls, 1);
  });

  test('renderer reload reuses identity and restores page order', () async {
    await bloc.close();
    await editorController.close();

    final firstElement = ShapeElement(
      id: 'first-renderer',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final secondElement = ShapeElement(
      id: 'second-renderer',
      firstPosition: const Point(30, 30),
      secondPosition: const Point(40, 40),
    );
    final firstRenderer = _VisibleTrackingRenderer(firstElement, 'layer');
    final secondRenderer = _VisibleTrackingRenderer(secondElement, 'layer');
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [firstElement, secondElement]),
      ],
    );
    var data = NoteData(Archive());
    final (newData, pageName) = data.setPage(page, 'Page');
    data = newData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: [secondRenderer, firstRenderer],
        visibleElements: [secondRenderer, firstRenderer],
        visibleUnbakedElements: [secondRenderer, firstRenderer],
        width: 100,
        height: 100,
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );

    await editorController.rendererCubit.loadElements(
      editorController,
      bloc.state,
    );

    expect(editorController.rendererCubit.renderers, [
      same(firstRenderer),
      same(secondRenderer),
    ]);
    expect(firstRenderer.disposeCalls, 0);
    expect(secondRenderer.disposeCalls, 0);
  });

  test('diagonal eraser drag crosses a pen in a rotated view', () async {
    await bloc.load();
    final handler = EraserHandler(EraserTool(strokeWidth: 10));
    addTearDown(() => handler.dispose(bloc));
    final context = _ToolEventContext();
    when(() => context.getDocumentBloc()).thenReturn(bloc);
    when(() => context.getEditorController()).thenReturn(editorController);
    when(() => context.getState())
        .thenAnswer((_) => bloc.state as DocumentLoadSuccess);
    when(() => context.getPage())
        .thenAnswer((_) => (bloc.state as DocumentLoadSuccess).page);
    when(() => context.refreshForegrounds()).thenAnswer((_) async {});
    final transform = editorController.transformCubit;
    transform.teleport(Offset.zero, 1.401, 6.2 * pi / 180);
    bloc.add(
      ElementsCreated([
        PenElement(
          id: 'cross',
          points: const [PathPoint(10, 80), PathPoint(90, 20)],
        ),
      ]),
    );
    await _settleBlocEvents();
    await handler.onPointerDown(
      PointerDownEvent(
        position: transform.state.globalToLocal(const Offset(20, 10)),
      ),
      context,
    );
    await handler.onPointerUp(
      PointerUpEvent(
        position: transform.state.globalToLocal(const Offset(80, 90)),
      ),
      context,
    );
    await _settleBlocEvents();
    final pens = (bloc.state as DocumentLoadSuccess).page.layers.single.content
        .cast<PenElement>();
    expect(pens, hasLength(2));
    expect(pens.first.points.last.x, closeTo(42, 1e-6));
    expect(pens.last.points.first.x, closeTo(58, 1e-6));
  });

  test('pan during page setup cannot leave a stale visibility index', () async {
    const size = Size(200, 200);
    final cubit = editorController.rendererCubit;
    final state = (bloc.state as DocumentLoadSuccess).copyWith(
      page: DocumentPage(
        layers: [
          DocumentLayer(
            id: 'second-page-layer',
            content: [
              PenElement(
                id: 'stroke',
                points: const [PathPoint(10, 70), PathPoint(90, 70)],
              ),
            ],
          ),
        ],
      ),
    );
    final loading = cubit.loadElements(editorController, state);
    // A transform notification queries the previous viewport during setup.
    cubit.visibleRenderers(Offset.zero & size);
    await loading;
    editorController.transformCubit.teleport(
      const Offset(-10, 0),
      0.518,
      -pi / 4,
    );
    await cubit.bake(editorController, state, viewportSize: size, reset: true);
    expect(
      cubit.state.cameraViewport.visibleElements.map((r) => r.element.id),
      ['stroke'],
    );
    final pixels = await _renderViewportPixels(state, editorController, size);
    expect(pixels, contains(lessThan(200)));
  });

  test('a delayed bake respects layers made visible while waiting', () async {
    const size = Size(200, 200);
    await bloc.load();
    bloc.add(
      ElementsCreated([
        PenElement(
          id: 'stroke',
          points: const [PathPoint(10, 70), PathPoint(90, 70)],
        ),
      ]),
    );
    await _settleBlocEvents();
    bloc.add(const LayerVisibilityChanged('second-page-layer', false));
    await _settleBlocEvents();
    final pending = bloc.delayedBake(viewportSize: size, reset: true);
    bloc.add(const LayerVisibilityChanged('second-page-layer', true));
    await _settleBlocEvents();
    await pending;
    final state = bloc.state as DocumentLoadSuccess;
    expect(state.invisibleLayers, isEmpty);
    final viewport = editorController.rendererCubit.state.cameraViewport;
    expect(viewport.baked, isTrue);
    expect(viewport.invisibleLayers, isEmpty);
    final pixels = await _renderViewportPixels(state, editorController, size);
    expect(pixels, contains(lessThan(200)));
  });

  test('failed visible renderer is retried', () async {
    await bloc.close();
    await editorController.close();

    final element = ShapeElement(
      id: 'failed-visible',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final renderer = _ThrowingVisibleRenderer(element, 'layer');
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [element]),
      ],
    );
    var data = NoteData(Archive());
    final (nextData, pageName) = data.setPage(page, 'Page 1');
    data = nextData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: [renderer],
        visibleElements: [renderer],
        visibleUnbakedElements: [renderer],
        width: 100,
        height: 100,
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );

    await editorController.rendererCubit.loadElements(
      editorController,
      bloc.state,
    );
    await editorController.rendererCubit.loadElements(
      editorController,
      bloc.state,
    );

    expect(renderer.onVisibleCalls, 2);
  });

  test('pdf renderer catches document load failures', () async {
    await editorController.close();

    final element = PdfElement(source: 'test.pdf', width: 100, height: 100);
    final renderer = PdfRenderer(element, 'layer');
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [element]),
      ],
    );
    var data = NoteData(Archive());
    final (nextData, pageName) = data.setPage(page, 'Page 1');
    data = nextData;
    final assetService = _ThrowingPdfAssetService();
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: [renderer],
        visibleElements: [renderer],
        visibleUnbakedElements: [renderer],
        width: 100,
        height: 100,
      ),
    );
    final docState = DocumentLoadSuccess(
      data,
      page: page,
      pageName: pageName,
      fileSystem: fileSystem,
      windowCubit: windowCubit,
      assetService: assetService,
      absolute: editorController.saveCubit.state.absolute,
    );

    await renderer.onVisible(
      editorController,
      docState,
      const CameraTransform(),
      const Size(100, 100),
    );

    expect(assetService.pdfLoads, 1);
    expect(renderer.image, isNull);
    expect(renderer.renderedScale, isNull);
  });

  test('waypoint edits protect existing destinations and allow explicit replacement', () async {
    const first = Waypoint('First', Point(10, 20), 1);
    const second = Waypoint('Second', Point(40, 50), 2);
    final collision = second.copyWith(name: first.name);
    bloc
      ..add(const WaypointCreated(first))
      ..add(const WaypointCreated(second))
      ..add(WaypointCreated(collision))
      ..add(WaypointChanged(second.name, collision));
    await _settleBlocEvents();
    expect(bloc.state.page!.waypoints, [first, second]);
    bloc
      ..add(WaypointRemoved(second.name))
      ..add(WaypointChanged(first.name, collision));
    await _settleBlocEvents();
    expect(bloc.state.page!.waypoints, [collision]);
    const origin = Waypoint(null, Point(13, 26), 2);
    bloc.add(const WaypointChanged(null, origin));
    await _settleBlocEvents();
    expect(bloc.state.page!.getOriginWaypoint(), origin);
  });

  test('a page named after another page ID stays independent', () async {
    final initial = bloc.state as DocumentLoadSuccess;
    final firstId = initial.data.getPages(true).first;
    bloc.add(PageRenamed(initial.pageName, firstId));
    await _settleBlocEvents();

    final renamed = bloc.state as DocumentLoadSuccess;
    expect(renamed.data.getPages(), ['Page 1', firstId]);
    expect(renamed.pageName, '1.$firstId');
    expect(renamed.page.layers.first.id, 'second-page-layer');

    const area = Area(
      name: 'Only on first',
      width: 10,
      height: 10,
      position: Point(0, 0),
    );
    bloc.add(AreasDuplicated(area, [firstId]));
    await _settleBlocEvents();

    final state = bloc.state as DocumentLoadSuccess;
    expect(state.data.getPage(firstId)?.areas, [area]);
    expect(state.page.areas, isEmpty);
  });

  Future<DocumentLoadSuccess> send(DocumentEvent event) async {
    final change = bloc.stream.first;
    bloc.add(event);
    final state = await change;
    await _settleBlocEvents();
    return state as DocumentLoadSuccess;
  }

  Future<void> drawTwoLayers() async {
    await bloc.load();
    Future<DocumentLoadSuccess> draw(String id, double y) => send(
      ElementsCreated([
        PenElement(id: id, points: [PathPoint(10, y), PathPoint(90, y)]),
      ]),
    );
    await draw('bottom', 30);
    await send(const LayerCreated(id: 'top'));
    await send(const CurrentLayerChanged('top'));
    await draw('top-stroke', 70);
  }

  test(
    'hiding or removing the active layer keeps new strokes visible',
    () async {
      await drawTwoLayers();
      await send(const LayerVisibilityChanged('top', false));
      expect(bloc.state.currentLayer, 'second-page-layer');
      await send(const LayersMerged(['top'], true));
      expect(bloc.state.currentLayer, 'second-page-layer');
      await send(const LayerCreated(id: 'active'));
      await send(const CurrentLayerChanged('active'));
      await send(const LayerRemoved('active'));
      final state = await send(ElementsCreated([PenElement(id: 'new-stroke')]));
      expect(state.currentLayer, 'second-page-layer');
      expect(state.getLayer().content.last.id, 'new-stroke');
      expect(state.isLayerVisible('top'), isFalse);
      expect(state.page.getLayer('top').content.single.id, 'top-stroke');
    },
  );

  test('moving a selection keeps existing target members in place', () async {
    await drawTwoLayers();
    bloc.add(const ElementsLayerMoved(['bottom', 'top-stroke'], 'top'));
    await _settleBlocEvents();
    final page = bloc.state.page!;
    expect(page.getLayer('second-page-layer').content, isEmpty);
    expect(page.getLayer('top').content.map((element) => element.id), [
      'top-stroke',
      'bottom',
    ]);
  });

  test(
    'a missing or unchanged move target leaves the document intact',
    () async {
      await drawTwoLayers();
      final before = bloc.state;
      bloc.add(const ElementsLayerMoved(['bottom'], 'deleted-layer'));
      await _settleBlocEvents();
      expect(bloc.state, same(before));
      bloc.add(const ElementsLayerMoved(['top-stroke'], 'top'));
      await _settleBlocEvents();
      expect(bloc.state, same(before));
    },
  );

  test('merge down keeps both strokes after zooming', () async {
    await drawTwoLayers();
    const size = Size(200, 200);
    final cubit = editorController.rendererCubit;
    await cubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      viewportSize: size,
      reset: true,
    );
    bloc.add(const LayersMerged(['top', 'second-page-layer'], false));
    await _settleBlocEvents();
    editorController.transformCubit.teleport(Offset.zero, 2);
    final state = bloc.state as DocumentLoadSuccess;
    await cubit.bake(editorController, state, viewportSize: size, reset: true);
    expect(cubit.renderers.map((r) => r.layer), ['top', 'top']);
    final pixels = await _renderViewportPixels(state, editorController, size);
    for (final y in [60, 140]) {
      expect(pixels[(200 * y + 80) * 4], lessThan(200));
    }
  });

  test(
    'removing a layer discards its strokes and preserves hidden layers',
    () async {
      await drawTwoLayers();
      bloc.add(const LayerVisibilityChanged('second-page-layer', false));
      await _settleBlocEvents();
      bloc.add(const LayerRemoved('top'));
      await _settleBlocEvents();
      final state = bloc.state as DocumentLoadSuccess;
      expect(state.isLayerVisible('second-page-layer'), isFalse);
      expect(state.isLayerVisible(state.currentLayer), isTrue);
      expect(state.page.layers.last.id, state.currentLayer);
      expect(state.getLayer().content, isEmpty);
      bloc.add(const LayerVisibilityChanged('second-page-layer', true));
      await _settleBlocEvents();
      expect(
        editorController.rendererCubit.renderers.map((r) => r.element.id),
        ['bottom'],
      );
    },
  );

  test('duplicating layers creates new layers with new element ids', () async {
    final firstElement = ShapeElement(
      id: 'first-element',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final secondElement = ShapeElement(
      id: 'second-element',
      firstPosition: const Point(30, 30),
      secondPosition: const Point(40, 40),
    );
    bloc
      ..add(const LayerChanged('second-page-layer', name: 'Original layer'))
      ..add(ElementsCreated([firstElement]))
      ..add(const LayerVisibilityChanged('second-page-layer', false))
      ..add(const LayerCreated(id: 'other-layer', name: 'Other layer'))
      ..add(const CurrentLayerChanged('other-layer'))
      ..add(ElementsCreated([secondElement]));
    await _settleBlocEvents();

    bloc.add(const LayersMerged(['second-page-layer', 'other-layer'], true));
    await _settleBlocEvents();

    final state = bloc.state as DocumentLoadSuccess;
    final layers = state.page.layers;
    expect(layers, hasLength(4));
    expect(layers[0].id, 'second-page-layer');
    expect(layers[1].id, isNot('second-page-layer'));
    expect(layers[1].name, 'Original layer');
    expect(layers[1].content.single.id, isNot(firstElement.id));
    expect(layers[2].id, 'other-layer');
    expect(layers[3].id, isNot('other-layer'));
    expect(layers[3].name, 'Other layer');
    expect(layers[3].content.single.id, isNot(secondElement.id));
    expect(state.currentLayer, layers[3].id);
    expect(state.invisibleLayers, containsAll(['second-page-layer']));
    expect(state.invisibleLayers, contains(layers[1].id));
    expect(state.invisibleLayers, isNot(contains(layers[3].id)));
    expect(
      editorController.rendererCubit.renderers.map(
        (renderer) => renderer.layer,
      ),
      layers.map((layer) => layer.id),
    );
  });

  test('resetInput clears active pointers and buttons', () async {
    editorController.inputCubit.addPointer(12);
    editorController.inputCubit.setButtons(kPrimaryMouseButton);

    await editorController.toolCubit.resetInput(
      bloc,
      editorController.inputCubit,
    );

    expect(editorController.inputCubit.state.pointers, isEmpty);
    expect(editorController.inputCubit.state.buttons, isNull);
  });

  test('adding a combined highlight immediately unbakes its group', () async {
    await bloc.close();
    await editorController.close();

    final existingElement = PenElement(
      id: 'existing',
      combineId: 'highlighter',
      points: const [PathPoint(10, 20), PathPoint(40, 20)],
    );
    final existingRenderer = Renderer<PadElement>.fromInstance(existingElement);
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [existingElement]),
      ],
    );
    var data = NoteData(Archive());
    final (nextData, pageName) = data.setPage(page, 'Page 1');
    data = nextData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: [existingRenderer],
        visibleElements: [existingRenderer],
        visibleUnbakedElements: [existingRenderer],
        width: 100,
        height: 100,
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );
    await editorController.rendererCubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      viewportSize: const Size(100, 100),
      pixelRatio: 1,
      reset: true,
    );
    expect(
      editorController.rendererCubit.state.cameraViewport.bakedElements,
      isNotEmpty,
    );

    bloc.add(
      ElementsCreated([
        PenElement(
          id: 'new',
          combineId: 'highlighter',
          points: const [PathPoint(20, 20), PathPoint(50, 20)],
        ),
      ]),
    );
    await _settleBlocEvents();

    final viewport = editorController.rendererCubit.state.cameraViewport;
    expect(viewport.bakedElements, isEmpty);
    expect(
      viewport.unbakedElements.whereType<PenRenderer>().map(
        (renderer) => renderer.element.combineId,
      ),
      everyElement('highlighter'),
    );
    expect(viewport.unbakedElements, hasLength(2));
  });

  test('embedded replacement rebakes the updated element', () async {
    await bloc.close();
    await editorController.close();

    final element = ShapeElement(
      id: 'shape',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(40, 20),
    );
    final renderer = Renderer<PadElement>.fromInstance(element);
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [element]),
      ],
    );
    var data = NoteData(Archive());
    final (nextData, pageName) = data.setPage(page, 'Page 1');
    data = nextData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: [renderer],
        visibleElements: [renderer],
        visibleUnbakedElements: [renderer],
        width: 100,
        height: 100,
      ),
      embedding: Embedding(internal: true),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );
    final state = bloc.state as DocumentLoadSuccess;
    await editorController.rendererCubit.bake(
      editorController,
      state,
      viewportSize: const Size(100, 100),
      pixelRatio: 1,
      reset: true,
    );

    final updated = Renderer<PadElement>.fromInstance(
      element.copyWith(rotation: 90),
    );
    await editorController.stateChanged(
      state,
      bloc,
      replacedElements: [updated],
    );

    final viewport = editorController.rendererCubit.state.cameraViewport;
    expect(viewport.bakedElements, hasLength(1));
    expect(viewport.bakedElements.single.rotation, 90);
    expect(viewport.unbakedElements, isEmpty);
  });

  test(
    'same-page navigation moves the camera without replacing document state',
    () async {
      final initial = bloc.state as DocumentLoadSuccess;
      final saved = editorController.saveCubit.state.saved;

      bloc.add(
        PageChanged(
          initial.pageName,
          position: const Point(300, 450),
          zoom: 1.75,
        ),
      );
      await _settleBlocEvents();

      expect(
        editorController.transformCubit.state.position,
        const Offset(300, 450),
      );
      expect(editorController.transformCubit.state.size, 1.75);
      expect(bloc.state, same(initial));
      expect(editorController.saveCubit.state.saved, saved);
    },
  );

  test(
    'navigation and layer selection keep redo until the next edit',
    () async {
      final other = bloc.state.data!.getPages(true).first;
      await send(PageChanged(other));
      expect(bloc.canUndo, isFalse);
      await send(const LayerCreated(id: 'ink'));
      await send(const CurrentLayerChanged('ink'));
      await send(ElementsCreated([PenElement(id: 'stroke')]));
      await send(const CurrentLayerChanged('first-page-layer'));
      bloc.undo();
      expect(bloc.state.page!.content, isEmpty);
      await send(const LayerVisibilityChanged('ink', false));
      await send(const LayerChanged('ink', name: ''));
      expect(bloc.canRedo, isTrue);
      bloc.redo();
      expect(bloc.state.page!.content.single.id, 'stroke');
      expect(bloc.state.currentLayer, 'first-page-layer');
      expect((bloc.state as DocumentLoadSuccess).invisibleLayers, {'ink'});
      bloc.undo();
      await send(ElementsCreated([PenElement(id: 'replacement')]));
      expect(bloc.canRedo, isFalse);
    },
  );

  // Drafts can emit intermediate states before the requested page is active.
  Future<DocumentLoadSuccess> switchPage(String name) async {
    final switched = bloc.stream.firstWhere((s) => s.pageName == name);
    bloc.add(PageChanged(name));
    return await switched as DocumentLoadSuccess;
  }

  test(
    'page changes retain strokes queued during background encoding',
    () async {
      final original = await send(
        ElementsCreated(List.generate(100, (i) => PenElement(id: 'old-$i'))),
      );
      final target = original.data.getPages(true).first;
      final switched = switchPage(target);
      bloc.add(
        ElementsCreated(
          [PenElement(id: 'late')],
          pageName: original.pageName,
          layer: original.currentLayer,
        ),
      );
      await switched;
      final result = await switchPage(original.pageName);
      expect(result.page.content.map((e) => e.id), contains('late'));
      await _settleBlocEvents();
    },
  );

  (PolygonHandler, EventContext) startPolygon() {
    final context = _ToolEventContext();
    when(() => context.getDocumentBloc()).thenReturn(bloc);
    when(() => context.getCameraTransform())
        .thenReturn(const CameraTransform());
    when(() => context.refreshForegrounds()).thenAnswer((_) async {});
    final handler = PolygonHandler(PolygonTool());
    editorController.toolCubit.replace(ToolRuntimeState(handler: handler));
    return (handler, context);
  }

  test('deleting a page discards its unfinished polygon', () async {
    final (handler, context) = startPolygon();
    handler.addPoint(context, const Offset(10, 10));
    await send(PageRemoved(bloc.state.pageName!));
    expect(handler.rendererStates, isEmpty);
    handler.dispose(bloc);
    await _settleBlocEvents();
    expect(bloc.state.page!.content, isEmpty);
  });

  for (final edit in [false, true]) {
    test(
      'page changes finish a polygon on its original page and layer (edit: $edit)',
      () async {
        final original = bloc.state as DocumentLoadSuccess;
        final (handler, context) = startPolygon();
        if (edit) {
          final polygon = PolygonElement(
            id: 'existing',
            points: const [PolygonPoint(10, 10), PolygonPoint(30, 20)],
          );
          await send(ElementsCreated([polygon]));
          handler.editElement(polygon, original.pageName);
        } else {
          handler.addPoint(context, const Offset(10, 10));
        }
        handler.addPoint(context, const Offset(50, 50));
        final target = original.data.getPages(true).first;
        final switched = await send(PageChanged(target));
        expect(switched.page.content, isEmpty);
        expect(handler.rendererStates, isEmpty);
        handler.dispose(bloc);
        final result = await switchPage(original.pageName);
        final layer = result.page.layers.single;
        expect(layer.id, original.currentLayer);
        final polygon = layer.content.single as PolygonElement;
        expect(polygon.points, hasLength(edit ? 3 : 2));
        await _settleBlocEvents();
      },
    );
  }

  test('page changes and session restore keep other layers hidden', () async {
    final second = bloc.state.pageName!;
    final first = bloc.state.data!.getPages(true).first;
    await send(const LayerVisibilityChanged('second-page-layer', false));
    final target = await send(PageChanged(first));
    expect(target.currentLayer, 'first-page-layer');
    final copy = await send(LayersMerged(['second-page-layer'], true, second));
    final duplicate = copy.data.getPage(second)!.layers.last.id!;
    expect(duplicate, isNot('second-page-layer'));
    expect(copy.isLayerVisible(duplicate), isFalse);
    await send(LayerRemoved(duplicate, pageName: second));
    final edited = await send(ElementsCreated([PenElement(id: 'drawn')]));
    expect(edited.page.layers.single.content.single.id, 'drawn');
    final session = EditorSessionCubit.buildInitial(
      document: target.data,
      page: target.page,
      fallbackPageName: first,
      fallbackLocks: const PersistentLockState(),
      restored: PersistedDocumentState(
        layers: PersistedLayerState(invisibleLayers: target.invisibleLayers),
      ),
    );
    expect(session.layers.invisibleLayers, {'second-page-layer'});
    final back = await send(PageChanged(second));
    expect(back.currentLayer, isNot('first-page-layer'));
    expect(back.isLayerVisible(back.currentLayer), isTrue);
    expect(back.page.layers.single.content, isEmpty);
  });

  test('page changes restore only visible layers that still exist', () async {
    final initial = bloc.state as DocumentLoadSuccess;
    final first = initial.data.getPages(true).first;
    final second = initial.pageName;
    await bloc.close();
    final transform = TransformCubit(1);
    final session = EditorSessionCubit(
      service: DocumentStateService(fileSystem.buildDocumentStateSystem()),
      transformCubit: transform,
      initialState: PersistedDocumentState(pageName: second),
    );
    addTearDown(session.close);
    editorController = EditorController(
      settingsCubit,
      transform,
      const CameraViewport.unbaked(),
      editorSessionCubit: session,
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      initial.data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      initial.page,
      second,
    );

    Future<void> selectMiddle(String id) async {
      await send(LayerCreated(id: id));
      await send(LayerCreated(id: '$id-top'));
      await send(CurrentLayerChanged(id));
    }

    await selectMiddle('a');
    await send(PageChanged(first));
    await selectMiddle('b');
    final edited = await send(
      ElementsCreated([PenElement(id: 'late')], pageName: second),
    );
    expect(
      edited.data.getPage(second)!.getLayer('a').content.single.id,
      'late',
    );
    expect((await send(PageChanged(second))).currentLayer, 'a');
    expect((await send(PageChanged(first))).currentLayer, 'b');
    await send(const LayerVisibilityChanged('a', false));
    expect((await send(PageChanged(second))).currentLayer, 'a-top');
    await send(LayerRemoved('b', pageName: first));
    expect((await send(PageChanged(first))).currentLayer, 'b-top');
    await send(const LayerVisibilityChanged('first-page-layer', false));
    await send(const LayerRemoved('first-page-layer'));
    bloc.undo();
    expect(session.state.layers.invisibleLayers, contains('first-page-layer'));
    bloc.redo();
    expect(
      session.state.layers.invisibleLayers,
      isNot(contains('first-page-layer')),
    );
  });

  test(
    'presentation frames keep pending tools, presets and layer visibility',
    () async {
      await drawTwoLayers();
      await send(const LayerVisibilityChanged('top', false));
      await send(ToolCreated(RulerTool(id: 'pending')));
      final edited = await send(
        ExportPresetCreated('Poster', [const AreaPreset(name: 'A')]),
      );
      final change = bloc.stream.first;
      bloc.add(const PresentationModeEntered(AnimationTrack(), false));
      final state = await change as DocumentPresentationState;
      expect(state.invisibleLayers, {'top'});
      final tick = bloc.stream.first;
      bloc.add(const PresentationTick(1));
      final frame = await tick as DocumentPresentationState;
      expect(frame.invisibleLayers, {'top'});
      expect(state.info, edited.info);
      final saved = (await frame.saveData()).getInfo()!;
      expect(saved.tools.last.id, 'pending');
      expect(saved.exportPresets.last.name, 'Poster');
      expect(bloc.canUndo, isFalse);
      await send(const PresentationModeExited());
      bloc.undo();
      expect(bloc.state, isA<DocumentLoadSuccess>());
      expect(bloc.state.info!.exportPresets, isEmpty);
    },
  );

  test(
    'area renames preserve bounds and preset references and reject duplicates',
    () async {
      const a = Area(name: 'A', position: Point(0, 0), width: 10, height: 10);
      const b = Area(name: 'B', position: Point(30, 0), width: 10, height: 10);
      final other = bloc.state.data!.getPages(true).first;
      final page = bloc.state.pageName!;
      await send(
        AreasCreated([
          const AreaPreset(area: a),
          const AreaPreset(area: b),
          AreaPreset(page: other, area: a),
        ]),
      );
      await send(
        ExportPresetCreated('Poster', [
          AreaPreset(page: page, name: 'A'),
          const AreaPreset(page: 'Page 1', name: 'A'),
          AreaPreset(page: page, name: 'A', area: a),
          const AreaPreset(name: 'A'),
        ]),
      );
      final active = await send(const CurrentAreaChanged('A'));
      bloc.add(AreaChanged('A', a.copyWith(name: 'B')));
      await _settleBlocEvents();
      expect(bloc.state, same(active));
      final changed = await send(AreaChanged('A', a.copyWith(name: 'C')));
      expect(changed.currentArea?.name, 'C');
      expect(bloc.isInBounds(const Offset(5, 5)), isTrue);
      expect(bloc.isInBounds(const Offset(30, 5)), isFalse);
      final offscreen = await send(
        AreaChanged('A', a.copyWith(name: 'D'), false, other),
      );
      final source = DocumentExportSource(
        bloc,
        offscreen,
        const ImageExportOptions(width: 10, height: 10),
      );
      final items = source.fromPreset(source.presets.single);
      expect(items.map((e) => e.name), ['C', 'D', 'A', 'C']);
    },
  );

  test(
    'a name-based action changes or removes only the first legacy duplicate',
    () async {
      const a = Area(name: 'A', position: Point(0, 0), width: 10, height: 10);
      final b = a.copyWith(position: const Point(30, 0));
      final added = await send(
        PagesAdded([
          PageAddedDetails(page: DocumentPage(areas: [a, b])),
        ]),
      );
      final updated = a.copyWith(width: 20);
      final changed = await send(AreaChanged('A', updated));
      expect(changed.page.areas, [updated, b]);
      final removed = await send(
        AreasRemoved([AreaPreset(page: added.pageName, name: 'A')]),
      );
      expect(removed.page.areas, [b]);
    },
  );

  test(
    'queued page imports bind presets to the explicit target and actual IDs',
    () async {
      final target = bloc.state.data!.getPages(true).first;
      final event = PagesAdded(
        [PageAddedDetails(name: target)],
        targetPage: target,
        exportPresets: [
          ExportPreset(
            name: 'Poster',
            areas: [
              const AreaPreset(),
              AreaPreset(page: target),
            ],
          ),
        ],
      );
      final payload = jsonEncode(event.toJson());
      final completed = bloc.stream.cast<DocumentLoadSuccess>().skip(1).first;
      for (var i = 0; i < 2; i++) {
        bloc.add(
          DocumentEvent.fromJson(jsonDecode(payload) as Map<String, dynamic>),
        );
      }
      final state = await completed;
      await _settleBlocEvents();
      final imported = state.data.getPages(true).skip(2);
      final presets = state.info.exportPresets;
      expect(imported, hasLength(2));
      expect(presets.map((e) => e.name).toSet(), hasLength(2));
      expect(presets.map((e) => e.areas.map((a) => a.page)), [
        for (final id in imported) [target, id],
      ]);
    },
  );

  test(
    'export presets follow renamed, reordered and renumbered pages',
    () async {
      final second = bloc.state.pageName!;
      final first = bloc.state.data!.getPages(true).first;
      await send(
        ExportPresetCreated('Poster', [
          AreaPreset(page: second, name: 'Cover', quality: 2),
          const AreaPreset(page: 'Page 2'),
          AreaPreset(page: first),
          const AreaPreset(),
        ]),
      );
      final renamed = await send(PageRenamed(second, 'Updated'));
      await send(PageReordered(renamed.pageName, 0));
      final expanded = await send(
        const PagesAdded([
          PageAddedDetails(name: 'New', index: 0),
          PageAddedDetails(name: 'Other', index: 1),
        ]),
      );
      final reopened = NoteData.fromData(await expanded.saveBytes());
      final preset = reopened.getInfo()!.exportPresets.single;
      expect(preset.areas.map((a) => a.page), [
        '2.Updated',
        '2.Updated',
        '3.Page 1',
        '',
      ]);
      expect(preset.areas.first.quality, 2);
    },
  );

  test(
    'renaming a page during image import keeps both edits on disk',
    () async {
      final oldId = bloc.state.pageName!;
      final edits = bloc.stream.cast<DocumentLoadSuccess>().take(2).toList();
      bloc
        ..add(
          ElementsCreated([
            ImageElement(
              id: 'photo',
              source: Uri.dataFromBytes(
                img.encodePng(img.Image(width: 1, height: 1)),
                mimeType: 'image/png',
              ).toString(),
              width: 1,
              height: 1,
            ),
          ]),
        )
        ..add(PageRenamed(oldId, 'Updated'));
      final saved = NoteData.fromData(await (await edits).last.saveBytes());
      expect(saved.getPages(), ['Page 1', 'Updated']);
      expect(saved.getPage('Updated')!.content.single.id, 'photo');
    },
  );

  test(
    'deleting a duplicate image preserves the original across save and reopen',
    () async {
      await bloc.load();
      final png = img.encodePng(img.Image(width: 16, height: 16));
      final original = await send(
        ElementsCreated([
          ImageElement(
            id: 'photo',
            source: Uri.dataFromBytes(png, mimeType: 'image/png').toString(),
            width: 16,
            height: 16,
          ),
        ]),
      );
      final source = original.page.content.single.sources.single;
      final copy = await send(
        PagesAdded([
          PageAddedDetails(page: original.page, name: 'Page 2', index: 2),
        ]),
      );
      expect(copy.pageName, isNot(original.pageName));
      expect(copy.page.content.single.sources.single, source);
      final edited = await send(const ElementsRemoved(['photo']));
      final reopened = NoteData.fromData(await edited.saveBytes());
      expect(reopened.getPage(copy.pageName)!.content, isEmpty);
      expect(reopened.getPage(original.pageName)!.content.single.sources, [
        source,
      ]);
      expect(reopened.getAsset(source), png);

      final cleared = await send(
        ElementsRemoved(['photo'], pageName: original.pageName),
      );
      expect(cleared.data.getAsset(source), isNull);
    },
  );

  test('deleting one PDF page keeps the bytes used by another page', () async {
    final first = bloc.state.data!.getPages(true).first;
    final bytes = Uint8List.fromList([1, 2, 3]);
    final imported = await send(
      ElementsCreated([
        PdfElement(
          id: 'first',
          source: Uri.dataFromBytes(
            bytes,
            mimeType: 'application/pdf',
          ).toString(),
          page: 0,
          width: 100,
          height: 100,
        ),
      ], pageName: first),
    );
    final pdf = imported.data.getPage(first)!.content.single as PdfElement;
    await send(ElementsCreated([pdf.copyWith(id: 'second', page: 1)]));
    final edited = await send(const ElementsRemoved(['second']));
    final reopened = NoteData.fromData(await edited.saveBytes());
    expect(reopened.getPage(first)!.content.single.sources, [pdf.source]);
    expect(reopened.getAsset(pdf.source), bytes);
  });

  test('an offscreen background protects its image until removed', () async {
    final png = img.encodePng(img.Image(width: 8, height: 8));
    final original = await send(
      ElementsCreated([
        ImageElement(
          id: 'photo',
          source: Uri.dataFromBytes(png, mimeType: 'image/png').toString(),
          width: 8,
          height: 8,
        ),
      ]),
    );
    final source = original.page.content.single.sources.single;
    final first = original.data.getPages(true).first;
    await send(
      DocumentBackgroundsChanged([
        Background.image(source: source, width: 8, height: 8),
      ], pageName: first),
    );
    final edited = await send(const ElementsRemoved(['photo']));
    expect(edited.data.getAsset(source), png);
    final cleared = await send(DocumentBackgroundsChanged([], pageName: first));
    expect(cleared.data.getAsset(source), isNull);
  });

  test('page navigation keeps the shared asset service alive', () async {
    final state = bloc.state as DocumentLoadSuccess;
    final data = state.data;
    final target = data.getPages(true).firstWhere((p) => p != state.pageName);
    final assets = _TrackingAssetService();
    await bloc.close();
    await editorController.close();
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      const CameraViewport.unbaked(),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'shared-assets.bfly'),
      assets,
      state.page,
      state.pageName,
    );
    final switched = bloc.stream.firstWhere(
      (s) => s is DocumentLoadSuccess && s.pageName == target,
    );
    bloc.add(PageChanged(target));
    await switched;
    await _settleBlocEvents();
    expect((bloc.state as DocumentLoadSuccess).assetService, same(assets));
    expect(
      await assets.trimmedPage.future,
      (bloc.state as DocumentLoadSuccess).page,
    );
    expect(assets.disposals, 0);
  });

  test(
    'importing existing PDF references does not invalidate shared bytes',
    () {
      final invalidated = <String>[];
      final source = '$kPdfArchiveDirectory/shared.pdf';
      final data = NoteData(Archive())
          .setAsset(source, Uint8List.fromList([1, 2]));
      final (_, elements) = importAssets((
        data,
        [
          PdfElement(source: source, page: 0, width: 100, height: 100),
          PdfElement(source: source, page: 1, width: 100, height: 100),
        ],
        onInvalidate: invalidated.add,
        alreadyImported: null,
        assets: null,
      ));
      expect(elements, hasLength(2));
      expect(invalidated, isEmpty);
    },
  );

  test('switching pages reloads the renderer in embeds', () async {
    await bloc.close();
    await editorController.close();

    final firstElement = ShapeElement(
      id: 'first-page-element',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final secondElement = ShapeElement(
      id: 'second-page-element',
      firstPosition: const Point(30, 30),
      secondPosition: const Point(40, 40),
    );
    final firstPage = DocumentPage(
      layers: [
        DocumentLayer(id: 'first-page-layer', content: [firstElement]),
      ],
    );
    final secondPage = DocumentPage(
      layers: [
        DocumentLayer(id: 'second-page-layer', content: [secondElement]),
      ],
    );
    var data = NoteData(Archive());
    final (firstData, firstPageName) = data.setPage(firstPage, 'Page 1');
    data = firstData;
    final (secondData, secondPageName) = data.setPage(secondPage, 'Page 2');
    data = secondData;
    final trackingController = _TrackingReloadEditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(),
      embedding: Embedding(internal: true),
    );
    editorController = trackingController;
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'embedded-pages-test.bfly'),
      null,
      firstPage,
      firstPageName,
    );

    bloc.add(PageChanged(secondPageName));
    await trackingController.reloadCompleted.future;

    final state = bloc.state as DocumentLoadSuccess;
    expect(state.pageName, secondPageName);
    expect(state.page, secondPage);
    expect(
      trackingController.rendererCubit.renderers.map((e) => e.element.id),
      [secondElement.id],
    );
  });

  test('partial pen viewport update keeps previews until each renderer is reported', () async {
    final state = bloc.state as DocumentLoadSuccess;
    final handler = PenHandler(PenTool(id: 'pen'));
    final strokePoints = List.generate(
      1000,
      (index) => PathPoint(index / 20, 20),
    );
    final element = PenElement(id: 'stroke', points: strokePoints);
    handler.elements[1] = element;
    final nextElement = PenElement(
      id: 'next-stroke',
      points: const [PathPoint(10, 30), PathPoint(40, 30)],
    );

    await handler.submitElements(bloc, [1]);
    handler.elements[2] = nextElement;
    await handler.submitElements(bloc, [2]);

    final submittedForegrounds = handler.createForegrounds(
      editorController,
      state.data,
      state.page,
      state.info,
    );
    expect(submittedForegrounds, hasLength(2));
    expect(
      (submittedForegrounds.first as PenRenderer).element.points,
      strokePoints,
    );

    final renderer = Renderer<PadElement>.fromInstance(
      element,
      state.currentLayer,
    );
    await renderer.setup(
      editorController.transformCubit,
      state.data,
      state.assetService,
      state.page,
    );
    await handler.onViewportUpdated(
      const CameraViewport.unbaked(),
      CameraViewport.unbaked(
        unbakedElements: [renderer],
        visibleElements: [renderer],
        visibleUnbakedElements: [renderer],
      ),
    );

    expect(
      handler.createForegrounds(
        editorController,
        state.data,
        state.page,
        state.info,
      ),
      hasLength(2),
    );
    expect(handler.onRenderersCreated(state.page, [renderer]), isTrue);
    expect(
      handler.createForegrounds(
        editorController,
        state.data,
        state.page,
        state.info,
      ),
      hasLength(1),
    );
    final nextRenderer = Renderer<PadElement>.fromInstance(nextElement);
    expect(handler.onRenderersCreated(state.page, [nextRenderer]), isTrue);
    expect(
      handler.createForegrounds(
        editorController,
        state.data,
        state.page,
        state.info,
      ),
      isEmpty,
    );

    renderer.dispose();
    nextRenderer.dispose();
  });

  test('bake records only elements visible in the current viewport', () async {
    await bloc.close();
    await editorController.close();

    final visibleElement = ShapeElement(
      id: 'visible',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final hiddenElement = ShapeElement(
      id: 'hidden',
      firstPosition: const Point(500, 500),
      secondPosition: const Point(520, 520),
    );
    final renderers = <Renderer<PadElement>>[
      Renderer.fromInstance(visibleElement),
      Renderer.fromInstance(hiddenElement),
    ];
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [visibleElement, hiddenElement]),
      ],
    );
    var data = NoteData(Archive());
    final (nextData, pageName) = data.setPage(page, 'Page 1');
    data = nextData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: renderers,
        visibleElements: renderers,
        visibleUnbakedElements: renderers,
        width: 100,
        height: 100,
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );

    await editorController.rendererCubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      viewportSize: const Size(100, 100),
      pixelRatio: 1,
      reset: true,
    );

    final viewport = editorController.rendererCubit.state.cameraViewport;
    expect(viewport.baked, isTrue);
    expect(
      viewport.visibleElements.map((renderer) => renderer.element.id),
      contains('visible'),
    );
    expect(
      viewport.visibleElements.map((renderer) => renderer.element.id),
      isNot(contains('hidden')),
    );
    expect(viewport.visibleUnbakedElements, isEmpty);
  });

  test('changing the current layer rebuilds the layer caches', () async {
    await bloc.close();
    await editorController.close();

    final bottomElement = ShapeElement(
      id: 'bottom',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(90, 90),
    );
    final topElement = ShapeElement(
      id: 'top',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(90, 90),
    );
    final renderers = <Renderer<PadElement>>[
      _SolidRectRenderer(bottomElement, Colors.red, 'bottom-layer'),
      _SolidRectRenderer(topElement, Colors.blue, 'top-layer'),
    ];
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'bottom-layer', content: [bottomElement]),
        DocumentLayer(id: 'top-layer', content: [topElement]),
      ],
    );
    var data = NoteData(Archive());
    final (nextData, pageName) = data.setPage(page, 'Page 1');
    data = nextData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: renderers,
        visibleElements: renderers,
        visibleUnbakedElements: renderers,
        width: 100,
        height: 100,
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );

    await editorController.rendererCubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      viewportSize: const Size(100, 100),
      pixelRatio: 1,
      reset: true,
    );
    final oldViewport = editorController.rendererCubit.state.cameraViewport;
    final cacheRebuilt = editorController.rendererCubit.stream.firstWhere(
      (state) =>
          !identical(state.cameraViewport.image, oldViewport.image) &&
          !identical(
            state.cameraViewport.aboveLayerImage,
            oldViewport.aboveLayerImage,
          ),
    );

    bloc.add(const CurrentLayerChanged('bottom-layer'));
    await cacheRebuilt;

    expect((bloc.state as DocumentLoadSuccess).currentLayer, 'bottom-layer');

    final newBottomElement = ShapeElement(
      id: 'new-bottom',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(90, 90),
    );
    final newBottomRenderer = _SolidRectRenderer(
      newBottomElement,
      Colors.green,
      'bottom-layer',
    );
    await editorController.rendererCubit.addUnbaked(
      editorController,
      bloc.state as DocumentLoadSuccess,
      [newBottomRenderer],
    );
    final pixels = await _renderViewportPixels(
      bloc.state as DocumentLoadSuccess,
      editorController,
      const Size(100, 100),
    );
    final centerPixel = (50 * 100 + 50) * 4;
    expect(pixels.sublist(centerPixel, centerPixel + 4), [33, 150, 243, 255]);
  });

  test('deleting an element from another layer rebuilds its cache', () async {
    await bloc.close();
    await editorController.close();

    final bottomElement = ShapeElement(
      id: 'bottom',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(40, 40),
    );
    final topElement = ShapeElement(
      id: 'top',
      firstPosition: const Point(60, 60),
      secondPosition: const Point(90, 90),
    );
    final renderers = <Renderer<PadElement>>[
      _SolidRectRenderer(bottomElement, Colors.red, 'bottom-layer'),
      _SolidRectRenderer(topElement, Colors.blue, 'top-layer'),
    ];
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'bottom-layer', content: [bottomElement]),
        DocumentLayer(id: 'top-layer', content: [topElement]),
      ],
    );
    var data = NoteData(Archive());
    final (nextData, pageName) = data.setPage(page, 'Page 1');
    data = nextData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: renderers,
        visibleElements: renderers,
        visibleUnbakedElements: renderers,
        width: 100,
        height: 100,
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );

    await editorController.rendererCubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      viewportSize: const Size(100, 100),
      pixelRatio: 1,
      reset: true,
    );
    final oldBelowLayerImage =
        editorController.rendererCubit.state.cameraViewport.belowLayerImage;
    final cacheRebuilt = editorController.rendererCubit.stream.firstWhere(
      (state) =>
          !identical(
            state.cameraViewport.belowLayerImage,
            oldBelowLayerImage,
          ) &&
          state.cameraViewport.bakedElements.every(
            (renderer) => renderer.element.id != bottomElement.id,
          ),
    );

    bloc.add(const ElementsRemoved(['bottom']));
    await cacheRebuilt;

    expect(
      (bloc.state as DocumentLoadSuccess).page.getLayer('bottom-layer').content,
      isEmpty,
    );
    final pixels = await _renderViewportPixels(
      bloc.state as DocumentLoadSuccess,
      editorController,
      const Size(100, 100),
    );
    final deletedElementPixel = (20 * 100 + 20) * 4;
    expect(pixels.sublist(deletedElementPixel, deletedElementPixel + 4), [
      255,
      255,
      255,
      255,
    ]);
  });

  test('incremental bake does not rebuild already baked renderers', () async {
    await bloc.close();
    await editorController.close();

    final existingElement = ShapeElement(
      id: 'existing',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final addedElement = ShapeElement(
      id: 'added',
      firstPosition: const Point(30, 30),
      secondPosition: const Point(40, 40),
    );
    final existingRenderer = _VisibleTrackingRenderer(existingElement, 'layer');
    final addedRenderer = _VisibleTrackingRenderer(addedElement, 'layer');
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [existingElement, addedElement]),
      ],
    );
    var data = NoteData(Archive());
    final (nextData, pageName) = data.setPage(page, 'Page 1');
    data = nextData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: [existingRenderer],
        visibleElements: [existingRenderer],
        visibleUnbakedElements: [existingRenderer],
        width: 100,
        height: 100,
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );

    final state = bloc.state as DocumentLoadSuccess;
    await editorController.rendererCubit.bake(
      editorController,
      state,
      viewportSize: const Size(100, 100),
      pixelRatio: 1,
      reset: true,
    );
    final existingBuildsAfterReset = existingRenderer.buildCalls;

    await addedRenderer.setup(
      editorController.transformCubit,
      state.data,
      state.assetService,
      state.page,
    );
    await editorController.rendererCubit.addUnbaked(editorController, state, [
      addedRenderer,
    ]);
    await editorController.rendererCubit.bake(
      editorController,
      state,
      viewportSize: const Size(100, 100),
      pixelRatio: 1,
    );

    expect(existingRenderer.buildCalls, existingBuildsAfterReset);
    expect(addedRenderer.buildCalls, greaterThan(0));
  });

  test('zooming into a cached stroke reveals the drawing inside it', () async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(autosave: false, flags: [kInfiniteZoomFlag]),
    );
    const size = Size(100, 100);
    const center = Offset(50, 50);
    const zoom = 1e8;
    final camera = editorController.transformCubit;
    final renderer = editorController.rendererCubit;
    camera.teleport(const Offset(1000, 1000));
    PenElement line(String id, double scale, SRGBColor color) => PenElement(
      id: id,
      zoom: scale,
      property: PenProperty(
        strokeWidth: 10 / scale,
        thinning: 0,
        paint: ElementPaint.solid(color: color),
      ),
      points: [
        for (final dx in [-30, -10, 10, 30]) PathPoint(1050 + dx / scale, 1050),
      ],
    );
    bloc.add(
      ElementsCreated([
        line('outer', 1, const SRGBColor(0xFFFF0000)),
        line('inner', zoom, const SRGBColor(0xFF0000FF)),
      ]),
    );
    await _settleBlocEvents();
    final state = bloc.state as DocumentLoadSuccess;
    await renderer.bake(editorController, state, viewportSize: size);
    expect(renderer.state.cameraViewport.baked, isTrue);
    camera.zoom(zoom, center);
    await renderer.updateVisibleElements(editorController, bloc);

    Future<void> checkDetail() async {
      final pixels = await _renderViewportPixels(state, editorController, size);
      Color sample(int y) {
        final index = (100 * y + 50) * 4;
        return Color.fromARGB(
          255,
          pixels[index],
          pixels[index + 1],
          pixels[index + 2],
        );
      }

      expect(sample(50), const Color(0xFF0000FF));
      expect(sample(60), const Color(0xFFFF0000));
    }

    await checkDetail();
    await renderer.bake(editorController, state, viewportSize: size);
    await checkDetail();
  });

  test(
    'submitting a stroke at fractional zoom keeps existing document pixels',
    () async {
      await bloc.close();
      await editorController.close();

      const viewportSize = Size(1600, 400);
      const pixelRatio = 2.0;
      final leftElement = ShapeElement(
        id: 'left',
        firstPosition: const Point(40, 40),
        secondPosition: const Point(160, 160),
      );
      final rightElement = ShapeElement(
        id: 'right',
        firstPosition: const Point(2500, 40),
        secondPosition: const Point(2800, 160),
      );
      final renderers = <Renderer<PadElement>>[
        _SolidRectRenderer(leftElement, Colors.red, 'layer'),
        _SolidRectRenderer(rightElement, Colors.blue, 'layer'),
      ];
      final page = DocumentPage(
        layers: [
          DocumentLayer(id: 'layer', content: [leftElement, rightElement]),
        ],
      );
      var data = NoteData(Archive());
      final (nextData, pageName) = data.setPage(page, 'Page 1');
      data = nextData;
      final transformCubit = TransformCubit(pixelRatio)
        ..teleport(const Offset(11.3, 17.7), 0.55);
      editorController = EditorController(
        settingsCubit,
        transformCubit,
        CameraViewport.unbaked(
          unbakedElements: renderers,
          visibleElements: renderers,
          visibleUnbakedElements: renderers,
        ),
      );
      bloc = DocumentBloc(
        fileSystem,
        editorController,
        windowCubit,
        data,
        const AssetLocation(path: 'test-note.bfly'),
        null,
        page,
        pageName,
      );
      final penHandler = PenHandler(PenTool(id: 'pen'));
      await editorController.toolCubit.changeTool(
        editorController,
        bloc,
        handler: penHandler,
        allowBake: false,
      );
      await editorController.rendererCubit.bake(
        editorController,
        bloc.state as DocumentLoadSuccess,
        viewportSize: viewportSize,
        pixelRatio: pixelRatio,
        reset: true,
      );
      final before = await _renderViewportPixels(
        bloc.state as DocumentLoadSuccess,
        editorController,
        viewportSize,
      );

      penHandler.elements[1] = PenElement(
        id: 'stroke',
        points: const [PathPoint(1000, 600), PathPoint(1800, 600)],
      );
      await penHandler.submitElements(bloc, [1]);
      await _settleBlocEvents();
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await _settleBlocEvents();
      final bakedViewport = editorController.rendererCubit.state.cameraViewport;
      expect(bakedViewport.unbakedElements, isEmpty);
      expect(
        bakedViewport.bakedElements.map((renderer) => renderer.element.id),
        contains('stroke'),
      );
      final after = await _renderViewportPixels(
        bloc.state as DocumentLoadSuccess,
        editorController,
        viewportSize,
      );

      // The submitted stroke is below this strip, so every compared RGBA byte
      // belongs to pre-existing document content or its white background.
      final unchangedByteCount = viewportSize.width.toInt() * 220 * 4;
      expect(
        after.sublist(0, unchangedByteCount),
        before.sublist(0, unchangedByteCount),
      );
    },
  );

  test('tool refresh without temporary handler does not reset bake', () async {
    await bloc.close();
    await editorController.close();

    final element = ShapeElement(
      id: 'existing',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final renderer = _VisibleTrackingRenderer(element, 'layer');
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [element]),
      ],
    );
    var data = NoteData(Archive());
    final (nextData, pageName) = data.setPage(page, 'Page 1');
    data = nextData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: [renderer],
        visibleElements: [renderer],
        visibleUnbakedElements: [renderer],
        width: 100,
        height: 100,
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );

    final state = bloc.state as DocumentLoadSuccess;
    await editorController.rendererCubit.bake(
      editorController,
      state,
      viewportSize: const Size(100, 100),
      pixelRatio: 1,
      reset: true,
    );
    final buildsAfterBake = renderer.buildCalls;

    await editorController.toolCubit.refresh(editorController, state);

    expect(renderer.buildCalls, buildsAfterBake);
  });

  test(
    'creating pen stroke through bloc keeps the next bake incremental',
    () async {
      await bloc.close();
      await editorController.close();

      final existingElement = ShapeElement(
        id: 'existing',
        firstPosition: const Point(10, 10),
        secondPosition: const Point(20, 20),
      );
      final existingRenderer = _VisibleTrackingRenderer(
        existingElement,
        'layer',
      );
      final page = DocumentPage(
        layers: [
          DocumentLayer(id: 'layer', content: [existingElement]),
        ],
      );
      var data = NoteData(Archive());
      final (nextData, pageName) = data.setPage(page, 'Page 1');
      data = nextData;
      editorController = EditorController(
        settingsCubit,
        TransformCubit(1),
        CameraViewport.unbaked(
          unbakedElements: [existingRenderer],
          visibleElements: [existingRenderer],
          visibleUnbakedElements: [existingRenderer],
          width: 100,
          height: 100,
        ),
      );
      bloc = DocumentBloc(
        fileSystem,
        editorController,
        windowCubit,
        data,
        const AssetLocation(path: 'test-note.bfly'),
        null,
        page,
        pageName,
      );
      final state = bloc.state as DocumentLoadSuccess;
      final penHandler = PenHandler(PenTool(id: 'pen'));
      await editorController.toolCubit.changeTool(
        editorController,
        bloc,
        handler: penHandler,
        allowBake: false,
      );
      await editorController.rendererCubit.bake(
        editorController,
        state,
        viewportSize: const Size(100, 100),
        pixelRatio: 1,
        reset: true,
      );
      final buildsAfterInitialBake = existingRenderer.buildCalls;

      penHandler.elements[1] = PenElement(
        id: 'stroke',
        points: const [PathPoint(30, 30), PathPoint(40, 40)],
      );
      await penHandler.submitElements(bloc, [1]);
      await _settleBlocEvents();
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await _settleBlocEvents();

      expect(existingRenderer.buildCalls, buildsAfterInitialBake);
      expect(
        editorController.rendererCubit.renderers.map((e) => e.element.id),
        contains('stroke'),
      );
    },
  );

  test('bake refreshes cached viewport when pixel ratio changes', () async {
    await bloc.close();
    await editorController.close();

    final element = ShapeElement(
      id: 'visible',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final renderers = <Renderer<PadElement>>[Renderer.fromInstance(element)];
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [element]),
      ],
    );
    var data = NoteData(Archive());
    final (nextData, pageName) = data.setPage(page, 'pixel-ratio-page');
    data = nextData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: renderers,
        visibleElements: renderers,
        visibleUnbakedElements: renderers,
        width: 100,
        height: 100,
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );

    await editorController.rendererCubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      viewportSize: const Size(100, 100),
      pixelRatio: 1,
      reset: true,
    );
    expect(editorController.rendererCubit.state.cameraViewport.pixelRatio, 1);
    expect(
      editorController.rendererCubit.state.cameraViewport.unbakedElements,
      isEmpty,
    );

    await editorController.rendererCubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      viewportSize: const Size(100, 100),
      pixelRatio: 2,
    );

    expect(editorController.rendererCubit.state.cameraViewport.pixelRatio, 2);
  });

  test(
    'bake snaps cached viewport to screen pixels at fractional zoom',
    () async {
      await bloc.close();
      await editorController.close();
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(
          autosave: false,
          renderResolution: RenderResolution.performance,
        ),
      );

      final element = ShapeElement(
        id: 'visible',
        firstPosition: const Point(10, 10),
        secondPosition: const Point(20, 20),
      );
      final renderers = <Renderer<PadElement>>[Renderer.fromInstance(element)];
      final page = DocumentPage(
        layers: [
          DocumentLayer(id: 'layer', content: [element]),
        ],
      );
      var data = NoteData(Archive());
      final (nextData, pageName) = data.setPage(page, 'Page 1');
      data = nextData;
      final transformCubit = TransformCubit(1);
      transformCubit.teleport(const Offset(12.3, 45.6), 1.37);
      editorController = EditorController(
        settingsCubit,
        transformCubit,
        CameraViewport.unbaked(
          unbakedElements: renderers,
          visibleElements: renderers,
          visibleUnbakedElements: renderers,
          width: 401,
          height: 303,
        ),
      );
      bloc = DocumentBloc(
        fileSystem,
        editorController,
        windowCubit,
        data,
        const AssetLocation(path: 'test-note.bfly'),
        null,
        page,
        pageName,
      );

      await editorController.rendererCubit.bake(
        editorController,
        bloc.state as DocumentLoadSuccess,
        viewportSize: const Size(401, 303),
        pixelRatio: 1,
        reset: true,
      );

      final viewport = editorController.rendererCubit.state.cameraViewport;
      final transform = editorController.transformCubit.state;
      final left = (viewport.x - transform.position.dx) * transform.size;
      final top = (viewport.y - transform.position.dy) * transform.size;
      final right = left + viewport.width!;
      final bottom = top + viewport.height!;

      expect(left, closeTo(left.roundToDouble(), 1e-9));
      expect(top, closeTo(top.roundToDouble(), 1e-9));
      expect(right, closeTo(right.roundToDouble(), 1e-9));
      expect(bottom, closeTo(bottom.roundToDouble(), 1e-9));
      expect(viewport.width, greaterThanOrEqualTo(401));
      expect(viewport.height, greaterThanOrEqualTo(303));
    },
  );

  test('no-argument bake reuses the measured viewport size', () async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        autosave: false,
        renderResolution: RenderResolution.normal,
      ),
    );
    const measuredSize = Size(401.25, 303.75);

    await editorController.rendererCubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      viewportSize: measuredSize,
      pixelRatio: 1.25,
      reset: true,
    );
    final first = editorController.rendererCubit.state.cameraViewport;

    await editorController.rendererCubit.unbake(
      editorController,
      bloc.state as DocumentLoadSuccess,
    );
    await editorController.rendererCubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      reset: true,
    );
    final second = editorController.rendererCubit.state.cameraViewport;

    expect(second.width, first.width);
    expect(second.height, first.height);
    expect(second.x, first.x);
    expect(second.y, first.y);
    expect(second.viewportSize, measuredSize);
    expect(second.pixelRatio, 1.25);
  });

  for (final (framing, remotePosition) in [
    (ThumbnailFraming.wholePage, const Point<double>(1000, 10)),
    (ThumbnailFraming.wholePage, const Point<double>(10, -1050)),
    (ThumbnailFraming.viewport, const Point<double>(1000, 10)),
  ]) {
    test(
      'automatic thumbnail uses $framing with content at $remotePosition',
      () async {
        final data = (bloc.state as DocumentLoadSuccess).data;
        await bloc.close();
        await editorController.close();
        when(() => settingsCubit.state).thenReturn(
          ButterflySettings(
            autosave: false,
            documentStatePersistence: framing == ThumbnailFraming.wholePage
                ? const DocumentStatePersistenceSettings()
                : DocumentStatePersistenceSettings(thumbnailFraming: framing),
          ),
        );
        final first = ShapeElement(
          id: 'near',
          firstPosition: const Point(10, 10),
          secondPosition: const Point(60, 60),
        );
        final second = ShapeElement(
          id: 'far',
          firstPosition: remotePosition,
          secondPosition: remotePosition + const Point<double>(50, 50),
        );
        final hidden = ShapeElement(
          id: 'hidden',
          firstPosition: const Point(100000, 100000),
          secondPosition: const Point(100050, 100050),
        );
        final renderers = <Renderer<PadElement>>[
          _SolidRectRenderer(first, const Color(0xFFFF0000), 'visible'),
          _SolidRectRenderer(second, const Color(0xFF0000FF), 'visible'),
          _SolidRectRenderer(hidden, const Color(0xFF00FF00), 'hidden'),
        ];
        final page = DocumentPage(
          layers: [
            DocumentLayer(id: 'visible', content: [first, second]),
            DocumentLayer(id: 'hidden', content: [hidden]),
          ],
          areas: const [
            Area(
              name: 'initial',
              position: Point(0, 0),
              width: 100,
              height: 100,
              isInitial: true,
            ),
          ],
        );
        // The thumbnail must use the active page, including content beyond
        // its viewport and initial area, rather than the first saved page.
        final (nextData, pageName) = data.setPage(page, 'Page 2');
        editorController = EditorController(
          settingsCubit,
          TransformCubit(1),
          CameraViewport.unbaked(
            unbakedElements: renderers,
            width: 100,
            height: 100,
          ),
        );
        bloc = DocumentBloc(
          fileSystem,
          editorController,
          windowCubit,
          nextData,
          const AssetLocation(path: 'test-note.bfly'),
          null,
          page,
          pageName,
          false,
          null,
          null,
          {'hidden'},
        );

        final bytes = await bloc.renderAutomaticThumbnail();
        expect(bytes, isNotNull);
        final codec = await ui.instantiateImageCodec(bytes!);
        addTearDown(codec.dispose);
        final frame = await codec.getNextFrame();
        final image = frame.image;
        addTearDown(image.dispose);
        expect(image.width, kThumbnailWidth);
        expect(image.height, kThumbnailHeight);
        final pixels = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!.buffer.asUint8List();
        var red = 0;
        var blue = 0;
        var green = 0;
        for (var i = 0; i < pixels.length; i += 4) {
          if (pixels[i] > 200 && pixels[i + 1] < 50 && pixels[i + 2] < 50) {
            red++;
          }
          if (pixels[i + 2] > 200 && pixels[i] < 50 && pixels[i + 1] < 50) {
            blue++;
          }
          if (pixels[i + 1] > 200 && pixels[i] < 50 && pixels[i + 2] < 50) {
            green++;
          }
        }
        expect(red, greaterThan(100));
        expect(
          blue,
          framing == ThumbnailFraming.wholePage ? greaterThan(100) : isZero,
        );
        expect(green, isZero);
      },
    );
  }

  test(
    'whole page thumbnail handles an empty page without a viewport',
    () async {
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(
          autosave: false,
          documentStatePersistence: DocumentStatePersistenceSettings(
            thumbnailFraming: ThumbnailFraming.wholePage,
          ),
        ),
      );
      final bytes = await bloc.renderAutomaticThumbnail();
      expect(bytes, isNotNull);
      final codec = await ui.instantiateImageCodec(bytes!);
      addTearDown(codec.dispose);
      final frame = await codec.getNextFrame();
      addTearDown(frame.image.dispose);
      expect(frame.image.width, kThumbnailWidth);
      expect(frame.image.height, kThumbnailHeight);
    },
  );

  test('renderImage does not hide already tracked visible renderers', () async {
    await bloc.close();
    await editorController.close();

    final element = ShapeElement(
      id: 'visible',
      firstPosition: const Point(10, 10),
      secondPosition: const Point(20, 20),
    );
    final renderer = _VisibleTrackingRenderer(element);
    final renderers = <Renderer<PadElement>>[renderer];
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [element]),
      ],
    );
    var data = NoteData(Archive());
    final (nextData, pageName) = data.setPage(page, 'Page 1');
    data = nextData;
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: renderers,
        visibleElements: renderers,
        visibleUnbakedElements: renderers,
        width: 100,
        height: 100,
      ),
    );
    bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'test-note.bfly'),
      null,
      page,
      pageName,
    );

    await editorController.rendererCubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      viewportSize: const Size(100, 100),
      pixelRatio: 1,
      reset: true,
    );
    renderer.onVisibleCalls = 0;
    renderer.onHiddenCalls = 0;
    await editorController.rendererCubit.renderImage(
      editorController,
      (bloc.state as DocumentLoadSuccess).data,
      page,
      (bloc.state as DocumentLoadSuccess).info,
      const ImageExportOptions(width: 100, height: 100),
      docState: bloc.state as DocumentLoadSuccess,
    );
    await editorController.rendererCubit.bake(
      editorController,
      bloc.state as DocumentLoadSuccess,
      viewportSize: const Size(100, 100),
      pixelRatio: 1,
      reset: true,
    );

    expect(renderer.onVisibleCalls, 0);
    expect(renderer.onHiddenCalls, 0);
  });

  test('render crops a PNG encoded larger than the requested image', () async {
    final state = bloc.state as DocumentLoadSuccess;
    final png = await editorController.rendererCubit.render(
      editorController,
      state.data,
      state.page,
      state.info,
      const ImageExportOptions(width: 100, height: 100),
      docState: state,
      imageToByteData: (source) async {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawImage(source, Offset.zero, Paint());
        final picture = recorder.endRecording();
        final oversized = await picture.toImage(200, 200);
        try {
          return await oversized.toByteData(format: ui.ImageByteFormat.png);
        } finally {
          oversized.dispose();
          picture.dispose();
        }
      },
    );

    expect(png, isNotNull);
    expect(png!.getUint32(16), 100);
    expect(png.getUint32(20), 100);
    final codec = await ui.instantiateImageCodec(Uint8List.sublistView(png));
    final image = (await codec.getNextFrame()).image;
    addTearDown(codec.dispose);
    addTearDown(image.dispose);
    final pixels = (await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    ))!;
    final edge = ((99 * 100) + 99) * 4;
    expect(pixels.getUint8(edge), 255);
    expect(pixels.getUint8(edge + 3), 255);
  });

  test(
    'renderImage passes quality as pixel ratio without offsetting scale',
    () async {
      await bloc.close();
      await editorController.close();

      final element = ShapeElement(
        id: 'aligned',
        firstPosition: const Point(10, 20),
        secondPosition: const Point(20, 30),
        property: const ShapeProperty(
          strokeWidth: 0,
          shape: RectangleShape(
            fillPaint: ElementPaint.solid(color: SRGBColor(0xFFFF0000)),
          ),
        ),
      );
      final renderer = _VisibleTrackingRenderer(element);
      final renderers = <Renderer<PadElement>>[renderer];
      final page = DocumentPage(
        layers: [
          DocumentLayer(id: 'layer', content: [element]),
        ],
      );
      var data = NoteData(Archive());
      final (nextData, pageName) = data.setPage(page, 'Page 1');
      data = nextData;
      editorController = EditorController(
        settingsCubit,
        TransformCubit(1),
        CameraViewport.unbaked(
          unbakedElements: renderers,
          visibleElements: renderers,
          visibleUnbakedElements: renderers,
          width: 10,
          height: 10,
        ),
      );
      bloc = DocumentBloc(
        fileSystem,
        editorController,
        windowCubit,
        data,
        const AssetLocation(path: 'test-note.bfly'),
        null,
        page,
        pageName,
      );

      final image = await editorController.rendererCubit.renderImage(
        editorController,
        data,
        page,
        (bloc.state as DocumentLoadSuccess).info,
        const ImageExportOptions(
          width: 10,
          height: 10,
          x: 10,
          y: 20,
          quality: 10,
        ),
        docState: bloc.state as DocumentLoadSuccess,
      );
      addTearDown(() => image?.dispose());

      expect(image, isNotNull);
      expect(image!.width, 100);
      expect(image.height, 100);
      expect(renderer.onVisibleCalls, 1);
      expect(renderer.lastVisibleSize, const Size(10, 10));
      expect(renderer.lastVisibleTransform?.position, const Offset(10, 20));
      expect(renderer.lastVisibleTransform?.size, 1);
      expect(renderer.lastVisibleTransform?.pixelRatio, 10);
    },
  );

  test(
    'renderImage restores renderers when export preparation fails',
    () async {
      final state = bloc.state as DocumentLoadSuccess;
      final cubit = editorController.rendererCubit;
      final element = ShapeElement(
        firstPosition: const Point(10, 10),
        secondPosition: const Point(20, 20),
      );
      final active = _VisibleTrackingRenderer(element);
      final temporary = _VisibleTrackingRenderer(element);
      final failing = _ThrowingVisibleRenderer(element);
      cubit.initializedElements.add(active);

      await expectLater(
        cubit.renderImage(
          editorController,
          state.data,
          state.page,
          state.info,
          const ImageExportOptions(width: 100, height: 100, quality: 2),
          cameraViewport: CameraViewport.unbaked(
            unbakedElements: [active, temporary, failing],
          ),
          docState: state,
        ),
        throwsStateError,
      );

      expect(failing.onVisibleCalls, 1);
      expect(temporary.onHiddenCalls, 1);
      expect(active.updateViewTransforms.map((t) => t.pixelRatio), [2, 1]);
    },
  );

  test(
    'renderImage refreshes initialized renderers at export quality',
    () async {
      await bloc.close();
      await editorController.close();

      final element = ShapeElement(
        id: 'scale-aware',
        firstPosition: const Point(0, 0),
        secondPosition: const Point(100, 100),
      );
      final renderer = _VisibleTrackingRenderer(element);
      final renderers = <Renderer<PadElement>>[renderer];
      final page = DocumentPage(
        layers: [
          DocumentLayer(id: 'layer', content: [element]),
        ],
      );
      var data = NoteData(Archive());
      final (nextData, pageName) = data.setPage(page, 'Page 1');
      data = nextData;
      editorController = EditorController(
        settingsCubit,
        TransformCubit(3),
        CameraViewport.unbaked(
          unbakedElements: renderers,
          visibleElements: renderers,
          visibleUnbakedElements: renderers,
        ),
      );
      bloc = DocumentBloc(
        fileSystem,
        editorController,
        windowCubit,
        data,
        const AssetLocation(path: 'test-note.bfly'),
        null,
        page,
        pageName,
      );
      final state = bloc.state as DocumentLoadSuccess;

      await editorController.rendererCubit.bake(
        editorController,
        state,
        viewportSize: const Size(100, 100),
        pixelRatio: 3,
        reset: true,
      );
      renderer.updateViewTransforms.clear();

      final image = await editorController.rendererCubit.renderImage(
        editorController,
        data,
        page,
        state.info,
        const ImageExportOptions(width: 100, height: 100, quality: 2),
        docState: state,
      );
      addTearDown(() => image?.dispose());

      expect(
        renderer.updateViewTransforms.map((transform) => transform.pixelRatio),
        [2, 3],
      );
    },
  );

  test(
    'renderImage keeps all four corners when raster size is clamped',
    () async {
      await bloc.close();
      await editorController.close();

      final elements = <ShapeElement>[
        ShapeElement(
          id: 'top-left',
          firstPosition: Point(10, 20),
          secondPosition: Point(20, 30),
          property: const ShapeProperty(
            strokeWidth: 0,
            shape: RectangleShape(
              fillPaint: ElementPaint.solid(color: SRGBColor(0xFFF44336)),
            ),
          ),
        ),
        ShapeElement(
          id: 'top-right',
          firstPosition: Point(100, 20),
          secondPosition: Point(110, 30),
          property: const ShapeProperty(
            strokeWidth: 0,
            shape: RectangleShape(
              fillPaint: ElementPaint.solid(color: SRGBColor(0xFFF44336)),
            ),
          ),
        ),
        ShapeElement(
          id: 'bottom-left',
          firstPosition: Point(10, 110),
          secondPosition: Point(20, 120),
          property: const ShapeProperty(
            strokeWidth: 0,
            shape: RectangleShape(
              fillPaint: ElementPaint.solid(color: SRGBColor(0xFFF44336)),
            ),
          ),
        ),
        ShapeElement(
          id: 'bottom-right',
          firstPosition: Point(100, 110),
          secondPosition: Point(110, 120),
          property: const ShapeProperty(
            strokeWidth: 0,
            shape: RectangleShape(
              fillPaint: ElementPaint.solid(color: SRGBColor(0xFFF44336)),
            ),
          ),
        ),
      ];
      final renderers = elements
          .map((element) => Renderer<PadElement>.fromInstance(element))
          .toList();
      final page = DocumentPage(
        layers: [DocumentLayer(id: 'layer', content: elements)],
      );
      var data = NoteData(Archive());
      final (nextData, pageName) = data.setPage(page, 'Page 1');
      data = nextData;
      editorController = EditorController(
        settingsCubit,
        TransformCubit(1),
        CameraViewport.unbaked(
          unbakedElements: renderers,
          visibleElements: renderers,
          visibleUnbakedElements: renderers,
        ),
      );
      bloc = DocumentBloc(
        fileSystem,
        editorController,
        windowCubit,
        data,
        const AssetLocation(path: 'test-note.bfly'),
        null,
        page,
        pageName,
      );
      final state = bloc.state as DocumentLoadSuccess;
      await Future.wait(
        renderers.map(
          (renderer) => Future.sync(
            () => renderer.setup(
              editorController.transformCubit,
              data,
              state.assetService,
              page,
            ),
          ),
        ),
      );

      for (final quality in [0.5, 2.0, 10.0]) {
        final rasterSizes = <Size>[];
        Future<ui.Image> cappedPictureToImage(
          ui.Picture picture,
          int width,
          int height,
        ) {
          rasterSizes.add(Size(width.toDouble(), height.toDouble()));
          const maxDimension = 128;
          final scale = min(1.0, maxDimension / max(width, height));
          return picture.toImage(
            max(1, (width * scale).floor()),
            max(1, (height * scale).floor()),
          );
        }

        final png = await editorController.rendererCubit.render(
          editorController,
          data,
          page,
          state.info,
          ImageExportOptions(
            width: 100,
            height: 100,
            x: 10,
            y: 20,
            quality: quality,
          ),
          docState: state,
          pictureToImage: quality == 10 ? cappedPictureToImage : null,
        );
        expect(png, isNotNull, reason: 'quality $quality');
        final codec = await ui.instantiateImageCodec(png!.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        final image = frame.image;
        try {
          final expectedDimension = quality == 10
              ? 128
              : (100 * quality).ceil();
          expect(image.width, expectedDimension);
          expect(image.height, expectedDimension);
          if (quality == 10) {
            expect(rasterSizes, const [Size(1000, 1000), Size(128, 128)]);
          }
          final pixelData = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final pixels = pixelData!.buffer.asUint8List();
          Color pixelAt(int x, int y) {
            final offset = (y * image.width + x) * 4;
            return Color.fromARGB(
              pixels[offset + 3],
              pixels[offset],
              pixels[offset + 1],
              pixels[offset + 2],
            );
          }

          expect(
            pixelAt(0, 0),
            const Color(0xFFF44336),
            reason: 'top-left at quality $quality',
          );
          expect(
            pixelAt(image.width - 1, 0),
            const Color(0xFFF44336),
            reason: 'top-right at quality $quality',
          );
          expect(
            pixelAt(0, image.height - 1),
            const Color(0xFFF44336),
            reason: 'bottom-left at quality $quality',
          );
          expect(
            pixelAt(image.width - 1, image.height - 1),
            const Color(0xFFF44336),
            reason: 'bottom-right at quality $quality',
          );
        } finally {
          image.dispose();
          codec.dispose();
        }
      }
    },
  );

  test(
    'renderImage exports the rotated view regardless of viewport state',
    () async {
      await bloc.close();
      await editorController.close();

      final element = ShapeElement(
        id: 'rotated-view',
        firstPosition: const Point(20, 0),
        secondPosition: const Point(30, 10),
      );
      final renderer = _SolidRectRenderer(element, Colors.red);
      final renderers = <Renderer<PadElement>>[renderer];
      final page = DocumentPage(
        layers: [
          DocumentLayer(id: 'layer', content: [element]),
        ],
      );
      var data = NoteData(Archive());
      final (nextData, pageName) = data.setPage(page, 'Page 1');
      data = nextData;
      editorController = EditorController(
        settingsCubit,
        TransformCubit(1),
        CameraViewport.unbaked(
          unbakedElements: renderers,
          visibleElements: renderers,
          visibleUnbakedElements: renderers,
          rendererStates: const {'rotated-view': RendererState.hidden},
        ),
      );
      bloc = DocumentBloc(
        fileSystem,
        editorController,
        windowCubit,
        data,
        const AssetLocation(path: 'test-note.bfly'),
        null,
        page,
        pageName,
      );

      final image = await editorController.rendererCubit.renderImage(
        editorController,
        data,
        page,
        (bloc.state as DocumentLoadSuccess).info,
        const ImageExportOptions(
          width: 50,
          height: 50,
          x: 10,
          y: 10,
          scale: 2,
          rotation: pi / 2,
          padding: ExportPadding(top: 7, right: 3, bottom: 11, left: 5),
        ),
        docState: bloc.state as DocumentLoadSuccess,
      );
      addTearDown(() => image?.dispose());

      expect(image, isNotNull);
      expect(image!.width, 58);
      expect(image.height, 68);
      final pixelData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      final pixels = pixelData!.buffer.asUint8List();
      Color pixelAt(int x, int y) {
        final offset = (y * image.width + x) * 4;
        return Color.fromARGB(
          pixels[offset + 3],
          pixels[offset],
          pixels[offset + 1],
          pixels[offset + 2],
        );
      }

      expect(pixelAt(15, 37), const Color(0xFFF44336));
      expect(pixelAt(30, 30), Colors.white);
    },
  );

  test('renderSVG applies camera rotation and element transforms', () async {
    await editorController.close();

    final element = ShapeElement(
      id: 'svg-transform',
      firstPosition: Point(10, -30),
      secondPosition: Point(20, -20),
      rotation: 45,
      shear: 0.25,
      property: ShapeProperty(
        strokeWidth: 0,
        shape: RectangleShape(
          fillPaint: ElementPaint.solid(color: SRGBColor(0xFFFF0000)),
        ),
      ),
    );
    final renderer = Renderer<PadElement>.fromInstance(element);
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'layer', content: [element]),
      ],
    );
    editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(
        unbakedElements: [renderer],
        visibleElements: [renderer],
        visibleUnbakedElements: [renderer],
      ),
    );

    final xml = await editorController.rendererCubit.renderSVG(
      NoteData(Archive()),
      page,
      const SvgExportOptions(
        width: 100,
        height: 100,
        x: 3,
        y: 4,
        scale: 2,
        rotation: pi / 2,
        padding: ExportPadding(top: 7, right: 3, bottom: 11, left: 5),
      ),
      assetService: (bloc.state as DocumentLoadSuccess).assetService,
    );
    final svg = xml.rootElement;
    final groups = svg.findAllElements('g').toList();

    expect(svg.getAttribute('viewBox'), '0 0 108.0 118.0');
    expect(groups, hasLength(2));
    final cameraMatrix = groups.first.getAttribute('transform')!;
    final matrixValues =
        RegExp(r'-?\d+(?:\.\d+)?(?:e[+-]?\d+)?', caseSensitive: false)
            .allMatches(cameraMatrix)
            .map((match) => double.parse(match.group(0)!))
            .toList();
    expect(cameraMatrix, startsWith('matrix('));
    expect(matrixValues, hasLength(6));
    final [a, b, c, d, tx, ty] = matrixValues;
    const baseCamera = CameraTransform(1, Offset(3, 4), 2, pi / 2);
    final camera = baseCamera.withPosition(
      baseCamera.localToGlobal(const Offset(-5, -7)),
    );
    for (final point in const [Offset.zero, Offset(10, 20), Offset(-5, 7)]) {
      final svgPoint = Offset(
        a * point.dx + c * point.dy + tx,
        b * point.dx + d * point.dy + ty,
      );
      final canvasPoint = camera.globalToLocal(point);
      expect(svgPoint.dx, closeTo(canvasPoint.dx, 1e-9));
      expect(svgPoint.dy, closeTo(canvasPoint.dy, 1e-9));
    }
    expect(groups.last.getAttribute('transform'), contains('rotate(45.0)'));
    expect(
      groups.last.getAttribute('transform'),
      contains('matrix(1 0 0.25 1 0 0)'),
    );
    expect(svg.findAllElements('path'), isNotEmpty);
  });
}
