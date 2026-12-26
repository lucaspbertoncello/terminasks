import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/notes/links/link_menu.dart';
import 'package:terminasks/ui/shared/keys/is_writing.dart';
import 'package:terminasks/ui/shared/scroll/reveal_focused.dart';

/// Takes Tab from the text of a note itself to its links and boxes, in the order
/// in which they are written. The one to which a key takes the focus comes into
/// sight, also from out of the text. A click scrolls nothing, and a field shows
/// its own caret.
class NoteTextOrder extends StatelessWidget {
  /// Creates the order around the text, which is [child].
  const NoteTextOrder({required this.child, super.key});

  // The text itself comes before everything in it.
  static const double _first = -1;

  // The room of the ring.
  static const EdgeInsets _around = EdgeInsets.all(4);

  /// The text, and everything in it that has a `FocusTraversalOrder`.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RevealFocused(
      // The menu of a link has the focus while it is open, and gives it back.
      isLent: isFocusIn<LinkMenu>,
      margin: _around,
      placeOf: (_, path, {required isByKey}) {
        return isByKey && !isWriting() ? path.first : null;
      },
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: FocusTraversalOrder(
          order: const NumericFocusOrder(_first),
          child: child,
        ),
      ),
    );
  }
}
