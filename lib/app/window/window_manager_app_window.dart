import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:terminasks/ui/window/app_window.dart';
import 'package:window_manager/window_manager.dart';

/// The real window, through the `window_manager` library.
///
/// It never shows, moves or sizes the window: the native code does, when the
/// first frame is ready.
final class WindowManagerAppWindow with WindowListener implements AppWindow {
  WindowManagerAppWindow._(this._askToEnd);

  // What the app needs to draw itself. linux/runner/my_application.cc says it
  // too: they change together.
  static const Size _minimumAppSize = Size(980, 640);

  // On Windows the least size is that of the whole window, and the library
  // takes from the app up to 8 px at each side, 8 at the foot and 1 at the top.
  static const Offset _windowsBorders = Offset(16, 9);

  final Future<void> Function() _askToEnd;
  bool _isAskingToEnd = false;
  final ValueNotifier<bool> _isMaximized = ValueNotifier(false);

  /// Takes the title bar of the system off the window and gives it a least
  /// size.
  ///
  /// Where Flutter does not know that the person closed the window, [askToEnd]
  /// is called: by default, it asks Flutter to end the app, once the app lets
  /// it.
  static Future<WindowManagerAppWindow> open({
    Future<void> Function() askToEnd = _askFlutterToEnd,
  }) async {
    final window = WindowManagerAppWindow._(askToEnd);
    // First, so that no change of the window is missed.
    windowManager.addListener(window);
    await windowManager.ensureInitialized();
    await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
    await windowManager.setMinimumSize(_minimumSize);
    if (_hidesCloseFromFlutter) {
      await windowManager.setPreventClose(true);
    }
    return window;
  }

  static Future<void> _askFlutterToEnd() {
    return ServicesBinding.instance.exitApplication(AppExitType.cancelable);
  }

  // On Linux the library takes the close of the window for itself, and Flutter
  // no longer asks the app whether it may end.
  static bool get _hidesCloseFromFlutter =>
      defaultTargetPlatform == TargetPlatform.linux;

  static Size get _minimumSize {
    return defaultTargetPlatform == TargetPlatform.windows
        ? _minimumAppSize + _windowsBorders
        : _minimumAppSize;
  }

  @override
  ValueListenable<bool> get isMaximized => _isMaximized;

  @override
  void onWindowMaximize() => _isMaximized.value = true;

  // Not onWindowRestore, which is the way back from minimized.
  @override
  void onWindowUnmaximize() => _isMaximized.value = false;

  @override
  void onWindowClose() {
    if (_hidesCloseFromFlutter && !_isAskingToEnd) {
      unawaited(_askOnce());
    }
  }

  // Flutter answers with an error to who asks again before its answer.
  Future<void> _askOnce() async {
    _isAskingToEnd = true;
    try {
      await _askToEnd();
    } finally {
      _isAskingToEnd = false;
    }
  }

  @override
  Future<void> startDragging() => windowManager.startDragging();

  @override
  Future<void> startResizing(WindowEdge edge) {
    return windowManager.startResizing(ResizeEdge.values.byName(edge.name));
  }

  @override
  Future<void> minimize() => windowManager.minimize();

  // Asks the window instead of trusting the events: the Mac sends none for a
  // window that is already maximized when it opens.
  @override
  Future<void> toggleMaximized() async {
    if (await windowManager.isMaximized()) {
      await windowManager.unmaximize();
    } else {
      await windowManager.maximize();
    }
  }

  @override
  Future<void> close() => windowManager.close();
}
