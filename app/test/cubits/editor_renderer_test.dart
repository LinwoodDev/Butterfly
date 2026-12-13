import 'dart:math';

import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CountingRenderer extends Renderer<ShapeElement> {
  _CountingRenderer(this.bounds) : super(ShapeElement());

  final Rect bounds;
  var boundsReads = 0;

  @override
  Rect get rect => bounds;

  @override
  Rect get expandedRect {
    boundsReads++;
    return bounds;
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('equivalent renderer states do not emit a runtime update', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final cubit = RendererCubit(SettingsCubit(preferences));
    final emissions = <RendererRuntimeState>[];
    final subscription = cubit.stream.listen(emissions.add);

    cubit.setRendererStates(
      rendererStates: const {'element': RendererState.visible},
    );
    cubit.setRendererStates(
      rendererStates: const {'element': RendererState.visible},
    );
    await Future<void>.delayed(Duration.zero);

    expect(emissions, hasLength(1));
    await subscription.cancel();
    await cubit.close();
  });

  test('spatial index reuses renderer bounds between queries', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final settings = SettingsCubit(preferences);
    final renderer = _CountingRenderer(const Rect.fromLTWH(10, 10, 20, 20));
    final cubit = RendererCubit(
      settings,
      RendererRuntimeState(
        cameraViewport: CameraViewport.unbaked(unbakedElements: [renderer]),
      ),
    );

    expect(cubit.visibleRenderers(const Rect.fromLTWH(0, 0, 100, 100)), [
      renderer,
    ]);
    expect(cubit.visibleRenderers(const Rect.fromLTWH(5, 5, 50, 50)), [
      renderer,
    ]);
    expect(renderer.boundsReads, 1);

    await cubit.close();
    await settings.close();
  });

  test('renderer uses safe bounds for a stored singular shear', () {
    final legacy = ShapeElement(
      firstPosition: const Point(10, 20),
      secondPosition: const Point(100, 200),
      rotation: 45,
      shear: tan(pi / 2),
    );
    final renderer = Renderer.fromInstance(legacy);
    final safeRenderer = Renderer.fromInstance(
      legacy.copyWith(shear: tan(89 * pi / 180)),
    );

    expect(renderer.expandedRect, safeRenderer.expandedRect);
    expect(renderer.element, legacy);
  });

  test('visibility uses measured viewport size after a rotated bake', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsCubit(await SharedPreferences.getInstance());
    final cubit = RendererCubit(
      settings,
      const RendererRuntimeState(
        cameraViewport: CameraViewport.unbaked(
          width: 1500,
          height: 1500,
          viewportSize: Size(800, 600),
        ),
      ),
    );
    final transform = TransformCubit(1)
      ..teleport(const Offset(20, 40), 1, pi / 4);
    expect(
      cubit.getViewportRect(transform),
      cubit.getViewportRect(transform, viewportSize: const Size(800, 600)),
    );
    await transform.close();
    await cubit.close();
    await settings.close();
  });

  test('rotated viewport snapping does not amplify its bounds', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final settings = SettingsCubit(preferences);
    final cubit = RendererCubit(settings);
    final transformCubit = TransformCubit(1)..teleport(Offset.zero, 1, pi / 4);
    const viewportSize = Size(1000, 600);

    final rawBounds = transformCubit.state.localToGlobalRect(
      Offset.zero & viewportSize,
    );
    final snappedBounds = cubit.getViewportRect(
      transformCubit,
      viewportSize: viewportSize,
    );
    final resolution = settings.state.renderResolution.multiplier;

    expect(cubit.rectContains(snappedBounds, rawBounds), isTrue);
    expect(
      snappedBounds.width,
      lessThanOrEqualTo(
        max(rawBounds.width, viewportSize.width * resolution) + 2,
      ),
    );
    expect(
      snappedBounds.height,
      lessThanOrEqualTo(
        max(rawBounds.height, viewportSize.height * resolution) + 2,
      ),
    );

    await transformCubit.close();
    await cubit.close();
    await settings.close();
  });
}
