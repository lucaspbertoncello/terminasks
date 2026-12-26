import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Moves the focus among the lines of a list, which are the [nodes] in their
/// order: the arrows down and up go to the next one, and around at the ends.
/// The list scrolls to show it.
///
/// Any other key, or the focus in none of them, is left for who is around.
KeyEventResult walkFocus(List<FocusNode> nodes, KeyEvent event) {
  final step = switch (event.logicalKey) {
    LogicalKeyboardKey.arrowDown => 1,
    LogicalKeyboardKey.arrowUp => -1,
    _ => 0,
  };
  final at = nodes.indexWhere((node) => node.hasPrimaryFocus);
  if (event is KeyUpEvent || step == 0 || at < 0) {
    return KeyEventResult.ignored;
  }
  final next = (at + step) % nodes.length;
  FocusTraversalPolicy.defaultTraversalRequestFocusCallback(
    nodes[next],
    alignmentPolicy: next > at
        ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
        : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
  );
  return KeyEventResult.handled;
}
