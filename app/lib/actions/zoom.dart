import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/services/display_calibration.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keybinder/keybinder.dart';

class ZoomIntent extends Intent {
  final bool reverse;
  final bool reset;

  const ZoomIntent({this.reverse = false, this.reset = false});
}

const zoomInShortcut = ShortcutDefinition(
  id: 'zoom_in',
  intent: ZoomIntent(reverse: false),
  defaultActivator: SingleActivator(LogicalKeyboardKey.add, control: true),
);

const zoomOutShortcut = ShortcutDefinition(
  id: 'zoom_out',
  intent: ZoomIntent(reverse: true),
  defaultActivator: SingleActivator(LogicalKeyboardKey.minus, control: true),
);

const resetZoomShortcut = ShortcutDefinition(
  id: 'reset_zoom',
  intent: ZoomIntent(reset: true),
  defaultActivator: SingleActivator(
    LogicalKeyboardKey.digit0,
    control: true,
    shift: true,
  ),
);

class ZoomAction extends Action<ZoomIntent> {
  final BuildContext context;

  ZoomAction(this.context);

  static double step(TransformCubit camera, double step, double reference) =>
      step * (camera.infiniteZoom ? camera.state.size : reference);

  @override
  void invoke(ZoomIntent intent) {
    final cubit = context.read<EditorController>();
    final viewport = cubit.rendererCubit.state.cameraViewport;
    final center = (viewport.viewportSize ?? viewport.toRealSize()).center(
      Offset.zero,
    );
    final transformCubit = cubit.transformCubit;
    final reference = displayZoom(context);
    final step = ZoomAction.step(
      transformCubit,
      cubit.settingsCubit.state.zoomStep,
      reference,
    );
    cubit.transformCubit.sizeConstrained(
      intent.reset
          ? reference
          : transformCubit.state.size + (intent.reverse ? -step : step),
      cursor: center,
      runtime: cubit,
    );
  }
}
