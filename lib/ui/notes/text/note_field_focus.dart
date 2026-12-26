import 'dart:async';

import 'package:flutter/widgets.dart';

/// Follows the focus of the field of a note: tells when the person takes it
/// somewhere else, and when it only went away for a while brings the note back
/// as it was.
final class NoteFieldFocus {
  /// Creates it for the field that has [_node].
  NoteFieldFocus(this._node, {required this._onLost, required this._onLeave})
    : _hadFocus = _node.hasFocus {
    _node.addListener(_follow);
  }

  final FocusNode _node;

  // Hears that the focus went away, for good or not.
  final VoidCallback _onLost;

  // Hears that the person left.
  final VoidCallback _onLeave;

  bool _hadFocus;

  // Whether what has the focus now gives it back: another window, or a menu.
  bool _isLent = false;

  /// Whether the note stays where it is, and does not scroll to the caret.
  bool get isStill => _isStill;
  bool _isStill = false;

  /// Stops following it.
  void dispose() => _node.removeListener(_follow);

  /// Lets a menu take the focus, if the field has it: the person still writes,
  /// and the note does not scroll when it comes back.
  void lend() => _isLent = _isLent || _node.hasFocus;

  /// Hears that the menu does not give the focus back: when nobody else did,
  /// the person left.
  void endLoan() {
    if (_isLent && !_node.hasFocus) {
      _isLent = false;
      _onLeave();
    }
  }

  /// Lets the note scroll to the caret when the focus comes back.
  void showCaret() => _isLent = false;

  void _follow() {
    final hadFocus = _hadFocus;
    _hadFocus = _node.hasFocus;
    if (_hadFocus) {
      _stayInPlace();
      return;
    }
    if (!hadFocus) {
      return;
    }
    _onLost();
    // While another window has the keyboard the root holds the focus, to give
    // it back.
    final FocusManager(:primaryFocus, :rootScope) = FocusManager.instance;
    if (primaryFocus == rootScope) {
      _isLent = true;
    } else if (!_isLent) {
      _onLeave();
    }
  }

  /// Coming back from another window or from a menu does not scroll: only the
  /// person does, who may be doing it now. Flutter goes to the caret whenever
  /// the focus comes: it asks for it right after this, to begin once the frame
  /// is done, and until then the note is still.
  void _stayInPlace() {
    if (!_isLent) {
      return;
    }
    _isLent = false;
    _isStill = true;
    scheduleMicrotask(() {
      WidgetsBinding.instance.addPostFrameCallback((_) => _isStill = false);
    });
  }
}
