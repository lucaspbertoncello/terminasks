import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/list/notes_row_frame.dart';
import 'package:terminasks/ui/shared/scroll/reveal_focused.dart';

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

  @override
  Widget build(BuildContext context) {
    return RevealFocused(placeOf: _rowToShow, child: widget.child);
  }

  /// The row with the focus in it.
  BuildContext? _rowToShow(
    FocusNode focus,
    List<BuildContext> path, {
    required bool isByKey,
  }) {
    final isGiven = _panel?.isGiven ?? false;
    if ((_panel?.isQuiet ?? false) || (!isByKey && !isGiven)) {
      // The mouse is already on it.
      return null;
    }
    return path.where((at) => at.widget is NotesRowFrame).lastOrNull;
  }
}
