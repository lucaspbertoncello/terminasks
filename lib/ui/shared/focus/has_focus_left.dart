import 'package:flutter/widgets.dart';

/// Whether the person took the focus away from [node], to somewhere else in the
/// app.
///
/// While another window has the keyboard, the root holds the focus, to give it
/// back: that is not leaving.
bool hasFocusLeft(FocusNode node) {
  final FocusManager(:primaryFocus, :rootScope) = FocusManager.instance;
  return !node.hasFocus && primaryFocus != rootScope;
}
