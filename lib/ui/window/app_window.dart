import 'package:flutter/foundation.dart';

/// An edge or a corner of the window, by which it is resized.
enum WindowEdge {
  /// The whole top, between the corners.
  top,

  /// The corner at the top left.
  topLeft,

  /// The corner at the top right.
  topRight,

  /// The whole left side, between the corners.
  left,

  /// The whole right side, between the corners.
  right,

  /// The whole bottom, between the corners.
  bottom,

  /// The corner at the bottom left.
  bottomLeft,

  /// The corner at the bottom right.
  bottomRight,
}

/// The window of the app, as the screen sees it.
abstract interface class AppWindow {
  /// Whether the window takes the whole screen.
  ValueListenable<bool> get isMaximized;

  /// Hands the drag that has just begun to the system, which moves the window.
  Future<void> startDragging();

  /// Hands the drag that has just begun to the system, which resizes the
  /// window by [edge].
  Future<void> startResizing(WindowEdge edge);

  /// Sends the window to the taskbar.
  Future<void> minimize();

  /// Maximizes the window, or gives it back the size it had before.
  Future<void> toggleMaximized();

  /// Closes the window, which ends the app.
  Future<void> close();
}
