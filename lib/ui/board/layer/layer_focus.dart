import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/focus/card_focus_node.dart';

/// Takes the focus back to [frame], the scope of the whole app, from wherever
/// it is inside of it.
///
/// What leaves the screen has to let the focus go first: on its own, Flutter
/// would give it to who had it before, and a card that gets it is selected.
void releaseFocus(FocusScopeNode frame) {
  final focused = FocusManager.instance.primaryFocus;
  if (focused == null || !focused.ancestors.contains(frame)) {
    return;
  }
  // Left from the field alone, it would stay in the scope of the dialog.
  final scope = focused.ancestors
      .takeWhile((node) => node != frame)
      .whereType<FocusScopeNode>()
      .lastOrNull;
  (scope ?? focused).unfocus();
}

/// Whether the focus is somewhere inside a [T].
bool isFocusIn<T extends Widget>() {
  final focused = FocusManager.instance.primaryFocus?.context;
  return focused?.findAncestorWidgetOfExactType<T>() != null;
}

/// Gives the focus to [node], unless what it was in left the screen. A card
/// takes it without its column scrolling.
void giveFocus(FocusNode node) {
  // Without a parent, it would take the focus when it came back.
  if (node.parent == null) {
    return;
  }
  if (node is CardFocusNode) {
    node.requestQuietly();
  } else {
    node.requestFocus();
  }
}
