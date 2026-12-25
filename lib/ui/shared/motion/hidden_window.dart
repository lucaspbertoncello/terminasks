import 'package:flutter/widgets.dart';

/// Knows when nobody sees what moves, so that it takes its place at once.
class HiddenWindow {
  /// Begins to follow the window. It calls [onHide] when the window is hidden,
  /// for what is moving to end.
  HiddenWindow({required VoidCallback onHide}) {
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _isHidden = true;
        onHide();
      },
      // What changed meanwhile is only built in the first frame.
      onShow: () => WidgetsBinding.instance.addPostFrameCallback(
        (_) => _isHidden = !WidgetsBinding.instance.framesEnabled,
      ),
    );
  }

  late final AppLifecycleListener _lifecycle;
  bool _isHidden = !WidgetsBinding.instance.framesEnabled;

  /// Whether the window is hidden, or is about to show its first frame after
  /// that.
  bool get isHidden => _isHidden;

  /// Lets the window go.
  void dispose() => _lifecycle.dispose();
}
