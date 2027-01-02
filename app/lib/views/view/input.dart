part of '../view.dart';

class _ViewportInputCoordinator {
  _ViewportInputCoordinator(
    this._settleSlide,
    this._context,
    TickerProvider vsync,
  ) {
    _wheelTicker = vsync.createTicker(_tickWheel);
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  final void Function(TransformCubit transformCubit) _settleSlide;
  final BuildContext _context;
  late final Ticker _wheelTicker;
  Offset _wheelRemaining = Offset.zero;
  Duration _wheelEnd = Duration.zero;
  Duration _wheelTime = Duration.zero;
  _PointerInputContext? _wheelInput;
  Offset? _wheelCursor;
  CameraTransform? _wheelCamera;
  final Map<int, PointerDeviceKind> _activePointers = {};
  DocumentSaveCubit? _inputSaveCubit;
  // A pointer remains unsettled until its queued up or cancel handler finishes.
  int _unsettledPointers = 0;
  final Map<int, PointerDeviceKind> _pointerKinds = {};
  final PointerShortcutManager _shortcutManager = .new();
  int? _heldShortcutKeyId;
  // Keep pointer and gesture callbacks in delivery order during tool changes.
  Lock _inputLock = .new();
  int _inputGeneration = 0;

  double _gestureScale = 1;
  bool _gestureScaled = false;
  double _gestureRotation = 0;
  double? _pendingTouchRotation = 0;
  bool _isTouchScaleGesture = false;
  int _gesturePointerCount = 0;
  bool? _handlerHandlesScaleGesture;
  Handler? _gestureHandler;
  RulerHandler? _ruler;
  int? _rulerPointer;
  ({int pointer, Offset center, Offset previous})? _rotationDrag;
  bool _cameraRotationGesture = false;

  bool _rotationShortcutPressed(HardwareKeyboard keyboard) {
    final activator = keybinder.getActivator(rotateDragShortcut.id);
    if (activator is! SingleActivator) return false;
    return keyboard.logicalKeysPressed.contains(activator.trigger) &&
        keyboard.isShiftPressed == activator.shift &&
        keyboard.isControlPressed == activator.control &&
        keyboard.isAltPressed == activator.alt &&
        keyboard.isMetaPressed == activator.meta;
  }

  bool get _isHandlerGesture => _handlerHandlesScaleGesture ?? true;

  void reset() {
    _stopWheel();
    _inputGeneration++;
    _inputLock = .new();
    _shortcutManager.reset();
    _activePointers.clear();
    _unsettledPointers = 0;
    _inputSaveCubit?.setCanvasInputActive(false);
    _inputSaveCubit = null;
    _pointerKinds.clear();
    _rotationDrag = null;
    _cameraRotationGesture = false;
    _resetRulerInteraction();
    _handlerHandlesScaleGesture = null;
    _gestureHandler = null;
    _heldShortcutKeyId = null;
  }

  void dispose() {
    reset();
    _wheelTicker.dispose();
    HardwareKeyboard.instance.removeHandler(_handleKey);
    _shortcutManager.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (event is! KeyUpEvent || event.logicalKey.keyId != _heldShortcutKeyId) {
      return false;
    }
    _releaseHoldShortcut();
    return false;
  }

  void _releaseHoldShortcut() {
    _heldShortcutKeyId = null;
    final cubit = _context.read<EditorController>();
    if (cubit.inputCubit.state.pointers.isNotEmpty) {
      cubit.toolCubit.setTemporaryState(TemporaryState.removeAfterRelease);
    } else {
      cubit.toolCubit.resetTemporaryHandler(
        _context.read<DocumentBloc>(),
        true,
        cubit.rendererCubit,
      );
    }
  }

  Future<void> beginTrackpadGesture() => _withInputLock(() {
    _stopWheel();
    _handlerHandlesScaleGesture = false;
  });

  EventContext createEventContext(BuildContext context, Size viewportSize) {
    final keyboard = HardwareKeyboard.instance;
    return EventContext(
      context,
      viewportSize,
      keyboard.isShiftPressed,
      keyboard.isAltPressed,
      keyboard.isControlPressed,
    );
  }

  bool _isTouchMoveGesture(EditorController controller) =>
      controller.inputCubit.moveEnabled &&
      controller.inputCubit.state.pointers.every(
        (pointer) => _pointerKinds[pointer] == .touch,
      );

  bool _isCurrentInput(int generation) =>
      _context.mounted && generation == _inputGeneration;

  Future<void> _withInputLock(FutureOr<void> Function() callback) {
    final generation = _inputGeneration;
    return _inputLock.synchronized(() async {
      if (!_isCurrentInput(generation)) return;
      await callback();
    });
  }

  Future<void> handleGesture(VoidCallback callback) => _withInputLock(() {
    if (_cameraRotationGesture) return;
    callback();
  });

  void cancelActiveTouches() {
    for (final entry in _activePointers.entries) {
      if (entry.value == .touch) {
        GestureBinding.instance.cancelPointer(entry.key);
      }
    }
  }

  bool handlePointer(PointerEvent event, _PointerInputContext input) {
    final pointer = event.pointer;
    final releasesPointer =
        event is PointerUpEvent || event is PointerCancelEvent;
    if (event is PointerDownEvent) {
      if (event.kind == .touch &&
          _activePointers.values.any(
            (kind) => kind == .stylus || kind == .invertedStylus,
          )) {
        return false;
      }
      if (event.kind == .stylus || event.kind == .invertedStylus) {
        // Release touch shortcuts and recognizers before the pen joins the
        // gesture arena. cancelPointer would defer this until after pen down.
        for (final entry in _activePointers.entries.toList()) {
          if (entry.value == .touch) {
            GestureBinding.instance.handlePointerEvent(
              PointerCancelEvent(pointer: entry.key, kind: .touch),
            );
          }
        }
      }
      _stopWheel();
      _activePointers[pointer] = event.kind;
      if (_unsettledPointers++ == 0) {
        final saveCubit = _inputSaveCubit = input.cubit.saveCubit;
        saveCubit.setCanvasInputActive(true);
      }
    } else if (!_activePointers.containsKey(pointer)) {
      // Ignore the rest of a sequence if its down was filtered out.
      return false;
    } else if (releasesPointer) {
      _activePointers.remove(pointer);
    }

    final generation = _inputGeneration;
    final handled = _withInputLock(
      () => switch (event) {
        PointerDownEvent() => _handlePointerDown(event, input),
        PointerMoveEvent() => _handlePointerMove(event, input),
        PointerUpEvent() => _handlePointerUp(event, input),
        PointerCancelEvent() => _handlePointerCancel(event, input),
        _ => null,
      },
    );
    unawaited(
      releasesPointer
          ? handled.whenComplete(() {
              if (_isCurrentInput(generation) && --_unsettledPointers == 0) {
                _inputSaveCubit?.setCanvasInputActive(false);
                _inputSaveCubit = null;
              }
            })
          : handled,
    );
    return true;
  }

  Future<void> _handlePointerDown(
    PointerDownEvent event,
    _PointerInputContext input, {
    bool skipShortcuts = false,
  }) async {
    final generation = _inputGeneration;
    final cubit = input.cubit;
    final getHandler = input.getHandler;
    final getEventContext = input.getEventContext;
    if (!skipShortcuts && cubit.inputCubit.state.pointers.isEmpty) {
      _cameraRotationGesture = false;
      final keyboard = HardwareKeyboard.instance;
      if (event.kind != PointerDeviceKind.touch &&
          event.kind != PointerDeviceKind.trackpad &&
          _rotationShortcutPressed(keyboard) &&
          !cubit.isEditingText) {
        _settleSlide(cubit.transformCubit);
        _cameraRotationGesture = true;
        _handlerHandlesScaleGesture = false;
        _rotationDrag = (
          pointer: event.pointer,
          center: getEventContext().viewportSize.center(Offset.zero),
          previous: event.localPosition,
        );
        _pointerKinds[event.pointer] = event.kind;
        cubit.inputCubit.addPointer(event.pointer);
        cubit.inputCubit.setButtons(event.buttons);
        return;
      }
    }
    if (_cameraRotationGesture) return;
    if (!skipShortcuts && cubit.inputCubit.state.pointers.isEmpty) {
      _settleSlide(cubit.transformCubit);
      _handlerHandlesScaleGesture = event.kind == .trackpad ? false : null;
    }
    if (!skipShortcuts) {
      if (event.kind == .stylus || event.kind == .invertedStylus) {
        cubit.inputCubit.detectPen(true);
      }
      final result = _shortcutManager.pointerDown(
        event,
        input.context.read<SettingsCubit>().state.inputConfiguration,
        allowRepeatedTap: !getHandler().handlesRepeatedTap(
          event,
          getEventContext(),
        ),
      );
      if (result.releasedEvents.isNotEmpty) {
        await _replayPointerEvents(result.releasedEvents, input);
      }
      if (result.consumed) return;
    }

    _pointerKinds[event.pointer] = event.kind;
    cubit.inputCubit.addPointer(event.pointer);
    cubit.inputCubit.setButtons(event.buttons);
    final handler = getHandler();
    final eventContext = getEventContext();
    final ruler = RulerHandler.getInteractiveRuler(
      cubit.toolCubit.state,
      handler,
      event.localPosition,
      eventContext.viewportSize,
    );
    if (event.kind != .touch && ruler != null) {
      _ruler = ruler;
      _rulerPointer = event.pointer;
      ruler.beginTransform(event.localPosition);
      return;
    }
    if (handler.canChange(event, eventContext)) {
      await _changeTemporaryTool(event.kind, event.buttons, input);
    }
    if (!_isCurrentInput(generation)) return;
    if (_isHandlerGesture) {
      await getHandler().onPointerDown(event, eventContext);
    }
  }

  Future<void> _handlePointerMove(
    PointerMoveEvent event,
    _PointerInputContext input, {
    bool skipShortcuts = false,
  }) async {
    final generation = _inputGeneration;
    final cubit = input.cubit;
    if (_cameraRotationGesture) {
      final drag = _rotationDrag;
      if (drag == null || drag.pointer != event.pointer) return;
      final previous = drag.previous - drag.center;
      final current = event.localPosition - drag.center;
      // Angles are undefined at the pivot; rebase there instead of jumping.
      if (previous.distance > 4 && current.distance > 4) {
        final delta = atan2(
          previous.dx * current.dy - previous.dy * current.dx,
          previous.dx * current.dx + previous.dy * current.dy,
        );
        cubit.transformCubit.rotateConstrained(
          delta,
          cursor: drag.center,
          runtime: cubit,
        );
        _delayBakeUnlessSmooth(cubit.settingsCubit.state, input.delayBake);
      }
      _rotationDrag = (
        pointer: drag.pointer,
        center: drag.center,
        previous: event.localPosition,
      );
      cubit.inputCubit.updateLastPosition(event.localPosition);
      return;
    }
    if (!skipShortcuts) {
      final result = _shortcutManager.pointerMove(event);
      if (result.releasedEvents.isNotEmpty) {
        await _replayPointerEvents(result.releasedEvents, input);
      }
      if (result.consumed) return;
    }

    if (!_isCurrentInput(generation)) return;
    final renderObject = input.context.findRenderObject();
    if (kIsWeb &&
        (renderObject is! RenderBox ||
            !renderObject.paintBounds.contains(event.localPosition))) {
      return;
    }
    cubit.inputCubit.updateLastPosition(event.localPosition);
    final ruler = _ruler;
    if (ruler != null && event.kind != .touch) {
      ruler.transformWithPointerMove(input.getEventContext(), event);
      return;
    }
    if (_isTouchMoveGesture(cubit)) {
      return;
    }
    if (_isHandlerGesture) {
      await input.getHandler().onPointerMove(event, input.getEventContext());
    }
  }

  Future<void> _handlePointerUp(
    PointerUpEvent event,
    _PointerInputContext input, {
    bool skipShortcuts = false,
  }) async {
    final generation = _inputGeneration;
    final cubit = input.cubit;
    if (_cameraRotationGesture) {
      if (_rotationDrag?.pointer != event.pointer) return;
      _rotationDrag = null;
      cubit.inputCubit.removePointer(event.pointer);
      _pointerKinds.remove(event.pointer);
      cubit.inputCubit.removeButtons();
      input.delayBake();
      return;
    }
    if (!skipShortcuts) {
      if (_ruler != null) {
        _shortcutManager.pointerCancel(event);
      } else {
        final result = _shortcutManager.pointerUp(
          event,
          getConfiguration: () =>
              input.context.read<SettingsCubit>().state.inputConfiguration,
          onTriggered: (shortcutId, pointerEvent) => invokePointerShortcut(
            input.context,
            shortcutId,
            pointerEvent,
            cubit,
            input.getHandler,
            input.getEventContext,
          ),
          onFallback: (events) => unawaited(
            _withInputLock(() => _replayPointerEvents(events, input)),
          ),
        );
        if (result.releasedEvents.isNotEmpty) {
          await _replayPointerEvents(result.releasedEvents, input);
        }
        if (result.consumed) {
          return;
        }
      }
    }

    if (!_isCurrentInput(generation)) return;
    cubit.inputCubit.updateLastPosition(event.localPosition);
    final wasRulerInteraction = _ruler != null;
    _resetRulerInteraction();
    if (!wasRulerInteraction && _isHandlerGesture) {
      await input.getHandler().onPointerUp(event, input.getEventContext());
    }
    if (!_isCurrentInput(generation)) return;
    cubit.inputCubit.removePointer(event.pointer);
    _pointerKinds.remove(event.pointer);
    if (wasRulerInteraction) cubit.inputCubit.removeButtons();
    if (cubit.inputCubit.state.pointers.isEmpty) {
      cubit.toolCubit.resetReleaseHandler(input.bloc, cubit.rendererCubit);
    }
  }

  Future<void> _replayPointerEvents(
    List<PointerEvent> events,
    _PointerInputContext input,
  ) async {
    final generation = _inputGeneration;
    for (final event in events) {
      if (!_isCurrentInput(generation)) return;
      // The caller holds the lock; replay directly to avoid acquiring it twice.
      switch (event) {
        case PointerDownEvent():
          await _handlePointerDown(event, input, skipShortcuts: true);
        case PointerMoveEvent():
          await _handlePointerMove(event, input, skipShortcuts: true);
        case PointerUpEvent():
          await _handlePointerUp(event, input, skipShortcuts: true);
        default:
          break;
      }
    }
  }

  void _handlePointerCancel(
    PointerCancelEvent event,
    _PointerInputContext input,
  ) {
    final cubit = input.cubit;
    if (_cameraRotationGesture) {
      if (_rotationDrag?.pointer == event.pointer) _rotationDrag = null;
      cubit.inputCubit.removePointer(event.pointer);
      _pointerKinds.remove(event.pointer);
      cubit.inputCubit.removeButtons();
      return;
    }
    if (_shortcutManager.pointerCancel(event)) {
      return;
    }
    _resetRulerInteraction();
    input.getHandler().onPointerCancel(event, input.getEventContext());
    cubit.inputCubit.removePointer(event.pointer);
    _pointerKinds.remove(event.pointer);
    cubit.inputCubit.removeButtons();
    if (cubit.inputCubit.state.pointers.isEmpty) {
      _handlerHandlesScaleGesture = null;
      cubit.toolCubit.resetReleaseHandler(
        _context.read<DocumentBloc>(),
        cubit.rendererCubit,
      );
    }
  }

  void _resetRulerInteraction() {
    _ruler?.endTransform();
    _ruler = null;
    _rulerPointer = null;
  }

  void _rebaseScaleGesture(ScaleUpdateDetails details) {
    _gesturePointerCount = details.pointerCount;
    _gestureScale = details.scale;
    _gestureScaled = false;
    _gestureRotation = details.rotation;
    _pendingTouchRotation = 0;
  }

  void _delayBakeUnlessSmooth(
    ButterflySettings settings,
    VoidCallback delayBake,
  ) {
    if (!settings.hasFlag('smoothNavigation')) delayBake();
  }

  Future<void> handleScaleStart(
    ScaleStartDetails details,
    _PointerInputContext input,
  ) => _withInputLock(() async {
    final generation = _inputGeneration;

    if (_cameraRotationGesture) return;

    final bufferedEvents = _shortcutManager.cancelPendingClickShortcut();

    if (bufferedEvents.isNotEmpty) {
      await _replayPointerEvents(bufferedEvents, input);
    }

    if (!_isCurrentInput(generation)) return;

    _startScaleGesture(details, input);
  });

  void _startScaleGesture(
    ScaleStartDetails details,
    _PointerInputContext input,
  ) {
    final cubit = input.cubit;
    final handler = input.getHandler();
    _gestureHandler = handler;
    final eventContext = input.getEventContext();

    _handlerHandlesScaleGesture ??= !_isTouchMoveGesture(cubit);

    if (_rulerPointer == null) {
      _ruler = RulerHandler.getInteractiveRuler(
        cubit.toolCubit.state,
        handler,
        details.localFocalPoint,
        eventContext.viewportSize,
      );
      _ruler?.beginTransform(details.localFocalPoint);
    }

    if (_ruler != null) {
      _handlerHandlesScaleGesture = false;
    } else if (_handlerHandlesScaleGesture != false) {
      _handlerHandlesScaleGesture = handler.onScaleStart(details, eventContext);
    } else {
      handler.onScaleStartAbort(details, eventContext);
    }

    _gestureScale = 1;
    _gestureScaled = false;
    _gestureRotation = 0;
    _pendingTouchRotation = 0;
    _isTouchScaleGesture = details.kind == .touch;
    _gesturePointerCount = details.pointerCount;
  }

  double _applyTouchRotationDeadzone(double delta, double degrees) {
    // Flutter's angle can wrap when the line between the fingers crosses pi.
    delta = (delta + pi) % (2 * pi) - pi;
    final pending = _pendingTouchRotation;
    if (pending == null || degrees == 0) return delta;
    final threshold = degrees.clamp(0, kMaxTouchRotationDeadzone) * pi / 180;
    final total = pending + delta;
    if (total.abs() <= threshold) {
      _pendingTouchRotation = total;
      return 0;
    }
    _pendingTouchRotation = null;
    return total - total.sign * threshold;
  }

  Future<void> handleScaleUpdate(
    ScaleUpdateDetails details,
    _PointerInputContext input,
  ) => handleGesture(() {
    final handler = _gestureHandler ?? input.getHandler();

    final ruler = _ruler;
    if (ruler != null) {
      if (_rulerPointer == null) {
        ruler.transformWithScaleUpdate(input.getEventContext(), details);
      }
      return;
    }
    if (_isHandlerGesture) {
      handler.onScaleUpdate(details, input.getEventContext());
      return;
    }

    final cubit = input.cubit;
    final settings = input.context.read<SettingsCubit>().state;
    // Explicit navigation tools must work even when touch navigation while
    // drawing is disabled, including a hand tool assigned to a pointer.
    if (handler is! GeneralHandHandler &&
        handler is! SelectHandler &&
        !settings.inputGestures) {
      return;
    }

    if (details.pointerCount != _gesturePointerCount) {
      _rebaseScaleGesture(details);
      return;
    }

    final panSensitivity = settings.panGestureSensitivity;
    final rotationDelta = details.rotation - _gestureRotation;
    _gestureRotation = details.rotation;
    cubit.transformCubit.moveConstrained(
      cubit.transformCubit.state.localToGlobalDelta(-details.focalPointDelta) *
          panSensitivity,
      runtime: cubit,
      bloc: input.bloc,
      currentArea: input.state.currentArea,
    );
    if (settings.rotateOnGesture) {
      final delta = _isTouchScaleGesture
          ? _applyTouchRotationDeadzone(
              rotationDelta,
              settings.touchRotationDeadzone,
            )
          : rotationDelta;
      cubit.transformCubit.rotateConstrained(
        delta * settings.rotationGestureSensitivity,
        cursor: details.localFocalPoint,
        runtime: cubit,
      );
    }

    final scaleDelta = details.scale / _gestureScale;
    if (scaleDelta != 1) _gestureScaled = true;
    cubit.transformCubit.zoomConstrained(
      (scaleDelta - 1) * settings.zoomGestureSensitivity + 1,
      cursor: details.localFocalPoint,
      runtime: cubit,
    );
    _gestureScale = details.scale;
    _delayBakeUnlessSmooth(settings, input.delayBake);
  });

  Future<void> handleScaleEnd(
    ScaleEndDetails details,
    _PointerInputContext input,
  ) => handleGesture(() {
    final cubit = input.cubit;
    if (_ruler != null) {
      _resetRulerInteraction();
      _handlerHandlesScaleGesture = null;
      _gestureHandler = null;
      cubit.inputCubit.removeButtons();
      return;
    }

    final isNavigation = !_isHandlerGesture;
    if (isNavigation && details.pointerCount > 0) return;

    (_gestureHandler ?? input.getHandler()).onScaleEnd(
      details,
      input.getEventContext(),
    );
    _gestureHandler = null;
    if (isNavigation) {
      final settings = input.context.read<SettingsCubit>().state;
      final sensitivity = settings.panGestureSensitivity;
      cubit.rendererCubit.cancelDelayedBake();
      cubit.transformCubit.slideConstrained(
        cubit.transformCubit.state.localToGlobalDelta(
              details.velocity.pixelsPerSecond,
            ) *
            sensitivity,
        // Flutter can report a tiny scale velocity even for a pure pan.
        _gestureScaled && _gestureScale > 0
            ? details.scaleVelocity /
                  _gestureScale *
                  settings.zoomGestureSensitivity
            : 0,
        runtime: cubit,
        currentArea: input.state.currentArea,
      );
      _delayBakeUnlessSmooth(settings, input.delayBake);
    }
    _resetRulerInteraction();
    cubit.inputCubit.removeButtons();
  });

  void handlePointerSignal(
    PointerSignalEvent event,
    _PointerInputContext input,
  ) {
    if (event is PointerScrollInertiaCancelEvent) _stopWheel();
    if (input.state is! DocumentLoadSuccess || event is! PointerScrollEvent) {
      return;
    }

    final settings = input.context.read<SettingsCubit>().state;
    final camera = input.cubit.transformCubit;
    _settleSlide(camera);
    final keyboard = HardwareKeyboard.instance;
    final zoom = keyboard.isControlPressed && !keyboard.isShiftPressed;
    final cursor = zoom ? event.localPosition : null;
    final delta = keyboard.isShiftPressed
        ? Offset(event.scrollDelta.dy, event.scrollDelta.dx)
        : event.scrollDelta;
    if (!settings.hasFlag('smoothNavigation') ||
        event.kind != .mouse ||
        MediaQuery.disableAnimationsOf(input.context)) {
      _stopWheel();
      _applyWheel(input, delta, cursor);
      return;
    }

    if (zoom != (_wheelCursor != null) || _wheelCamera != camera.state) {
      _stopWheel();
    }
    _wheelInput = input;
    _wheelCursor = cursor;
    _wheelCamera = camera.state;
    _wheelRemaining += delta;
    _wheelEnd = _wheelTime + const Duration(milliseconds: 160);
    if (!_wheelTicker.isActive) _wheelTicker.start();
  }

  void _stopWheel() {
    _wheelTicker.stop();
    _wheelRemaining = Offset.zero;
    _wheelTime = Duration.zero;
    _wheelInput = null;
    _wheelCamera = null;
    _wheelCursor = null;
  }

  void _tickWheel(Duration elapsed) {
    final input = _wheelInput!;
    final camera = input.cubit.transformCubit;
    if (!input.context.mounted ||
        camera.isClosed ||
        camera.state != _wheelCamera) {
      _stopWheel();
      return;
    }
    // Ease the remaining distance without restarting the ticker on each notch.
    final fraction =
        (elapsed - _wheelTime).inMicroseconds /
        (_wheelEnd - _wheelTime).inMicroseconds;
    final delta =
        _wheelRemaining * Curves.decelerate.transform(min(1, fraction));
    _wheelRemaining -= delta;
    _wheelTime = elapsed;
    if (delta != Offset.zero) _applyWheel(input, delta, _wheelCursor);
    _wheelCamera = camera.state;
    if (elapsed >= _wheelEnd) _stopWheel();
  }

  void _applyWheel(_PointerInputContext input, Offset delta, Offset? cursor) {
    final cubit = input.cubit;
    final settings = cubit.settingsCubit.state;
    final camera = cubit.transformCubit;
    if (cursor != null) {
      final amount =
          -(delta.dx + delta.dy / 2) * settings.zoomGestureSensitivity / 100;
      camera.zoomConstrained(
        camera.infiniteZoom || settings.hasFlag('smoothNavigation')
            ? exp(amount)
            : 1 + amount,
        cursor: cursor,
        runtime: cubit,
      );
    } else {
      camera.moveConstrained(
        camera.state.localToGlobalDelta(delta * settings.scrollPanSensitivity),
        runtime: cubit,
        bloc: input.bloc,
        currentArea: input.state.currentArea,
      );
    }
    input.delayBake();
  }

  Future<void> _changeTemporaryTool(
    PointerDeviceKind kind,
    int buttons,
    _PointerInputContext input,
  ) async {
    final generation = _inputGeneration;
    final context = input.context;
    final cubit = input.cubit;
    final config = context.read<SettingsCubit>().state.inputConfiguration;
    cubit.toolCubit.resetDownHandler(input.bloc, cubit.rendererCubit);
    var mapping = config.getPointerMapping(kind, buttons);

    final pressedKeys = HardwareKeyboard.instance.logicalKeysPressed;
    int? holdShortcutKeyId;
    for (final shortcut in config.holdShortcuts) {
      if (pressedKeys.contains(LogicalKeyboardKey(shortcut.keyId))) {
        mapping = shortcut.mapping;
        holdShortcutKeyId = shortcut.keyId;
        break;
      }
    }
    _heldShortcutKeyId = holdShortcutKeyId;

    switch (mapping) {
      case InputMapping(preset: final preset?):
        final tool = await context.read<ButterflyFileSystem>().getToolPreset(
          preset,
        );
        if (!_isCurrentInput(generation) || tool == null) return;
        await cubit.toolCubit.changeTemporaryHandler(
          context,
          cubit,
          tool,
          temporaryState: TemporaryState.removeAfterClick,
        );
      case InputMapping(value: InputMapping.handToolValue):
        cubit.toolCubit.changeTemporaryHandlerMove(cubit.rendererCubit);
        return;
      case InputMapping(value: final index) when index >= 0:
        await cubit.toolCubit.changeTemporaryHandlerIndex(
          context,
          cubit,
          index,
          temporaryState: TemporaryState.removeAfterClick,
        );
      default:
        return;
    }
    if (!_isCurrentInput(generation)) return;
    if (holdShortcutKeyId != null &&
        !HardwareKeyboard.instance.logicalKeysPressed.contains(
          LogicalKeyboardKey(holdShortcutKeyId),
        ) &&
        (_heldShortcutKeyId == null ||
            _heldShortcutKeyId == holdShortcutKeyId)) {
      _releaseHoldShortcut();
    }
  }
}
