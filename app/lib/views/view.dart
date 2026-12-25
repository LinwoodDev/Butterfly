import 'dart:ui' show FlutterView, ViewPadding;
import 'dart:async';
import 'dart:math';

import 'package:butterfly/actions/shortcuts.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly/services/pointer_shortcuts.dart';
import 'package:butterfly/services/import.dart';
import 'package:butterfly/services/logger.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:lw_sysapi/lw_sysapi.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:synchronized/synchronized.dart';

import '../view_painter.dart';

part 'view/canvas.dart';
part 'view/content.dart';
part 'view/input.dart';

class MainViewViewport extends StatefulWidget {
  const MainViewViewport({
    super.key,
    this.cancelTouchesOnSystemBarReveal = false,
  });

  final bool cancelTouchesOnSystemBarReveal;

  @override
  MainViewViewportState createState() => MainViewViewportState();
}

typedef _HandlerGetter = Handler Function();
typedef _EventContextGetter = EventContext Function();
typedef _PointerInputContext = ({
  BuildContext context,
  EditorController cubit,
  DocumentLoaded state,
  DocumentBloc bloc,
  _HandlerGetter getHandler,
  _EventContextGetter getEventContext,
  VoidCallback delayBake,
});

class MainViewViewportState extends State<MainViewViewport>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final GlobalKey<_ViewportCanvasState> _canvasKey = GlobalKey();
  late final _ViewportInputCoordinator _input;
  bool _initialBakePending = false;
  FlutterView? _view;
  ViewPadding? _systemPadding;
  Size? _physicalSize;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _view = View.of(context);
    _rememberViewMetrics();
  }

  void _rememberViewMetrics() {
    _systemPadding = _view?.viewPadding;
    _physicalSize = _view?.physicalSize;
  }

  @override
  void didChangeMetrics() {
    final previous = _systemPadding;
    final sameSize = _physicalSize == _view?.physicalSize;
    _rememberViewMetrics();
    final current = _systemPadding;
    if (!widget.cancelTouchesOnSystemBarReveal ||
        !sameSize ||
        previous == null ||
        current == null) {
      return;
    }
    if (current.bottom > previous.bottom ||
        current.left > previous.left ||
        current.right > previous.right) {
      _input.cancelActiveTouches();
    }
  }

  void openContextMenu() {
    final bloc = context.read<DocumentBloc>();
    final state = bloc.state;
    if (state is! DocumentLoaded) return;
    final cubit = context.read<EditorController>();
    final handler = _getViewportHandler(state, cubit);
    final renderBox = context.findRenderObject();
    if (renderBox is! RenderBox) return;
    final position =
        cubit.inputCubit.state.lastPosition ??
        renderBox.size.center(Offset.zero);
    handler.onContextMenu(
      position,
      EventContext(
        context,
        renderBox.size,
        HardwareKeyboard.instance.isShiftPressed,
        HardwareKeyboard.instance.isAltPressed,
        HardwareKeyboard.instance.isControlPressed,
      ),
    );
  }

  Future<void> _bake(Size viewportSize) => context.read<DocumentBloc>().bake(
    viewportSize: viewportSize,
    pixelRatio: MediaQuery.devicePixelRatioOf(context),
  );

  void _scheduleInitialBake(Size viewportSize) {
    if (_initialBakePending) return;
    _initialBakePending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (mounted) await _bake(viewportSize);
      } finally {
        _initialBakePending = false;
      }
    });
  }

  void _delayBake(Size viewportSize) =>
      context.read<DocumentBloc>().delayedBake(
        viewportSize: viewportSize,
        pixelRatio: MediaQuery.devicePixelRatioOf(context),
        testTransform: false,
      );

  @override
  void initState() {
    super.initState();
    _input = _ViewportInputCoordinator(
      (transformCubit) {
        _canvasKey.currentState?.settleSlide(transformCubit);
      },
      context,
      this,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _input.dispose();
    super.dispose();
  }

  @override
  void didHaveMemoryPressure() {
    context.read<DocumentBloc>().state.assetService?.trimMemory();
    unawaited(context.read<EditorController>().rendererCubit.trimMemory());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final bloc = context.read<DocumentBloc>();
    final controller = context.read<EditorController>();
    if (state == .hidden || state == .paused) didHaveMemoryPressure();
    if (state == .resumed) {
      if (!controller.rendererCubit.state.cameraViewport.baked) {
        unawaited(bloc.bake(reset: true));
      }
      return;
    }
    if (bloc.state is! DocumentLoadSuccess) return;
    _input.reset();
    controller.toolCubit.resetInput(bloc, controller.inputCubit);
    if (context.read<SettingsCubit>().state.autosave) {
      unawaited(bloc.save());
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final viewportSize = constraints.biggest;
            final bloc = context.read<DocumentBloc>();

            return BlocBuilder<DocumentBloc, DocumentState>(
              builder: (context, state) {
                if (state is! DocumentLoaded) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _LoadedViewport(
                  bloc: bloc,
                  state: state,
                  viewportSize: viewportSize,
                  input: _input,
                  canvasKey: _canvasKey,
                  bake: () => _scheduleInitialBake(viewportSize),
                  delayBake: () => _delayBake(viewportSize),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
