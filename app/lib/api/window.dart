import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

const _windowChannel = MethodChannel('linwood.dev/butterfly/window');

Future<void> applyNativeTitleBar(bool nativeTitleBar) async {
  if (kIsWeb) return;

  if (defaultTargetPlatform == .linux) {
    // Hidden title bars in window_manager add a shadow margin around FlView.
    // Keep Flutter's virtual frame aligned with the GTK input area.
    await _windowChannel.invokeMethod<void>(
      'setNativeTitleBar',
      nativeTitleBar,
    );
    return;
  }

  final window = WindowManager.instance.getCurrent();
  if (window != null) {
    window.titleBarStyle = nativeTitleBar
        ? TitleBarStyle.normal
        : TitleBarStyle.hidden;
    window.isWindowControlButtonsVisible = nativeTitleBar;
    window.dispose();
  }
}
