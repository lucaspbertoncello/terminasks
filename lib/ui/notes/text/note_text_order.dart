import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/notes/links/link_menu.dart';
import 'package:terminasks/ui/shared/keys/is_writing.dart';
import 'package:terminasks/ui/shared/scroll/reveal_card.dart';

/// Takes Tab from the text of a note itself to its links and boxes, in the order
/// in which they are written. The one to which a key takes the focus comes into
/// sight, also from out of the text. A click scrolls nothing, and a field shows
/// its own caret.
class NoteTextOrder extends StatefulWidget {
  /// Creates the order around the text, which is [child].
  const NoteTextOrder({required this.child, super.key});

  /// The text, and everything in it that has a `FocusTraversalOrder`.
  final Widget child;

  @override
  State<NoteTextOrder> createState() => _NoteTextOrderState();
}

class _NoteTextOrderState extends State<NoteTextOrder> {
  // The text itself comes before everything in it.
  static const double _first = -1;

  // The room of the ring.
  static const EdgeInsets _around = EdgeInsets.all(4);

  // Who had the focus last, here or not.
  FocusNode? _last;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_showFocused);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_showFocused);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: FocusTraversalOrder(
        order: const NumericFocusOrder(_first),
        child: widget.child,
      ),
    );
  }

  /// On its own, Flutter scrolls only in the way of the Tab.
  void _showFocused() {
    final FocusManager(:primaryFocus, :rootScope, :highlightMode) =
        FocusManager.instance;
    // The root has it while the window does not, and the menu of a link while
    // it is open; then they give it back, and the text stays where the person
    // left it.
    if (primaryFocus == rootScope ||
        primaryFocus == _last ||
        isFocusIn<LinkMenu>()) {
      return;
    }
    _last = primaryFocus;
    final focused = primaryFocus?.context;
    if (focused != null &&
        highlightMode == FocusHighlightMode.traditional &&
        !isWriting() &&
        _isHere(focused)) {
      unawaited(revealCard(focused, duration: Duration.zero, margin: _around));
    }
  }

  bool _isHere(BuildContext focused) {
    var isHere = false;
    focused.visitAncestorElements((above) {
      isHere = above == context;
      return !isHere;
    });
    return isHere;
  }
}
