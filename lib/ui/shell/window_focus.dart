import 'dart:ui';

import 'package:flutter/widgets.dart';

/// Gives the keyboard back to the app with its window, when who had the focus
/// left the screen meanwhile.
///
/// Flutter only gives the focus back to who is still there. Without this it
/// stays above everything that hears the keys, or falls on who had it before,
/// and a card that gets it is selected.
final class WindowFocus with WidgetsBindingObserver {
  // Who had the focus last. While the window does not have the keyboard,
  // Flutter keeps it with the root.
  FocusNode? _last;

  // The scopes around who had it last, from the closest: a node that left does
  // not know them any more.
  List<FocusScopeNode> _around = const [];

  /// Starts to follow the focus and the window.
  void start() {
    FocusManager.instance.addListener(_hear);
    WidgetsBinding.instance.addObserver(this);
  }

  /// Stops following them.
  void dispose() {
    // A frame may still be waited for.
    _last = null;
    FocusManager.instance.removeListener(_hear);
    WidgetsBinding.instance.removeObserver(this);
  }

  // The system tells of the keyboard and of the window apart, in any order.
  @override
  void didChangeViewFocus(ViewFocusEvent event) {
    if (event.state == ViewFocusState.focused) {
      _comeBack();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _comeBack();
    }
  }

  void _hear() {
    final FocusManager(:primaryFocus, :rootScope) = FocusManager.instance;
    if (primaryFocus != null && primaryFocus != rootScope) {
      _last = primaryFocus;
      _around = [...primaryFocus.ancestors.whereType<FocusScopeNode>()];
    }
  }

  void _comeBack() {
    final FocusManager(:primaryFocus, :rootScope) = FocusManager.instance;
    if (primaryFocus != rootScope) {
      return;
    }
    _replaceLast();
    // What changed with the window hidden only leaves in the next frame.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _replaceLast())
      ..ensureVisualUpdate();
  }

  /// Gives the focus to the closest scope that is still there, if who had it
  /// last cannot have it any more. Nobody hears of who Flutter chose: that is
  /// only told after this.
  void _replaceLast() {
    final last = _last;
    if (last != null && !_mayHaveFocus(last)) {
      final scope = _around.where(_mayHaveFocus).firstOrNull;
      if (scope != null) {
        _giveAlone(scope);
      }
    }
  }
}

bool _mayHaveFocus(FocusNode node) {
  return node.parent != null && node.canRequestFocus;
}

/// Gives the focus to [scope] itself, which forgets who in it had it before:
/// the next time that the window came back, one of them would get it.
void _giveAlone(FocusScopeNode scope) {
  final before = scope.focusedChild;
  if (before is FocusScopeNode) {
    before.requestScopeFocus();
  } else {
    before?.requestFocus();
  }
  // Only who has the focus, or is about to, makes its scope forget.
  before?.unfocus();
  scope.requestScopeFocus();
}
