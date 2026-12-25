import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:terminasks/ui/window/app_window.dart';
import 'package:window_manager/window_manager.dart';

/// The real window, through the `window_manager` library.
///
/// It never shows, moves or sizes the window: the native code does, when the
/// first frame is ready.
final class WindowManagerAppWindow with WindowListener implements AppWindow {
  WindowManagerAppWindow._();

  // What the app needs to draw itself.
  static const Size _minimumAppSize = Size(980, 640);

  // On Windows the least size is that of the whole window, and the library
  // takes from the app up to 8 px at each side, 8 at the foot and 1 at the top.
  static const Offset _windowsBorders = Offset(16, 9);

  final ValueNotifier<bool> _isMaximized = ValueNotifier(false);

  /// Takes the title bar of the system off the window and gives it a least
  /// size.
  static Future<WindowManagerAppWindow> open() async {
    final window = WindowManagerAppWindow._();
    // First, so that no change of the window is missed.
    windowManager.addListener(window);
    await windowManager.ensureInitialized();
    await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
    await windowManager.setMinimumSize(_minimumSize);
    return window;
  }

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
