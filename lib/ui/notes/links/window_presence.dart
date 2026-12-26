import 'dart:ui';

import 'package:flutter/widgets.dart';

/// Follows whether the person is in the window of the app, or went to another
/// program.
final class WindowPresence with WidgetsBindingObserver {
  /// Creates it, in the window until it hears otherwise.
  WindowPresence({required this._onLeave, required this._onReturn});

  final VoidCallback _onLeave;
  final VoidCallback _onReturn;

  // The system tells of the keyboard and of the window apart, in any order.
  bool _hasKeyboard = true;
  bool _isActive = true;

  /// Whether the person is here.
  bool get isHere => _hasKeyboard && _isActive;

  /// Starts to follow it.
  void start() {
    final state = WidgetsBinding.instance.lifecycleState;
    _isActive = state == null || state == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  /// Stops following it.
  void dispose() => WidgetsBinding.instance.removeObserver(this);

  // The app has only one window.
  @override
  void didChangeViewFocus(ViewFocusEvent event) {
    _update(() => _hasKeyboard = event.state == ViewFocusState.focused);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _update(() => _isActive = state == AppLifecycleState.resumed);
  }

  void _update(VoidCallback change) {
    final wasHere = isHere;
    change();
    if (isHere != wasHere) {
      (isHere ? _onReturn : _onLeave)();
    }
  }
}
