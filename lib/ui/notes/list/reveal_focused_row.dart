import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/list/notes_row_frame.dart';
import 'package:terminasks/ui/shared/scroll/reveal_card.dart';

/// Scrolls the list until the row that gets the focus is seen whole, when a key
/// took it there or it was given. A click scrolls nothing.
class RevealFocusedRow extends StatefulWidget {
  /// Creates it around the list, which is [child].
  const RevealFocusedRow({required this.child, super.key});

  /// The list, with what scrolls it.
  final Widget child;

  @override
  State<RevealFocusedRow> createState() => _RevealFocusedRowState();
}

class _RevealFocusedRowState extends State<RevealFocusedRow> {
  late final NotesFocusState? _panel = NotesFocus.maybeOf(context);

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
  Widget build(BuildContext context) => widget.child;

  void _showFocused() {
    final FocusManager(:primaryFocus, :rootScope, :highlightMode) =
        FocusManager.instance;
    // The root has it while the window does not, and then gives it back: the
    // list stays where the person left it.
    if (primaryFocus == rootScope || primaryFocus == _last) {
      return;
    }
    _last = primaryFocus;
    final isByKey = highlightMode == FocusHighlightMode.traditional;
    final isGiven = _panel?.isGiven ?? false;
    if ((_panel?.isQuiet ?? false) || (!isByKey && !isGiven)) {
      // The mouse is already on it.
      return;
    }
    if (_focusedRow() case final row?) {
      unawaited(revealCard(row, duration: Duration.zero));
    }
  }

  /// The row of this list with the focus in it, or null.
  BuildContext? _focusedRow() {
    BuildContext? row;
    var isHere = false;
    FocusManager.instance.primaryFocus?.context?.visitAncestorElements((above) {
      if (above.widget is NotesRowFrame) {
        row = above;
      }
      isHere = above == context;
      return !isHere;
    });
    return isHere ? row : null;
  }
}
