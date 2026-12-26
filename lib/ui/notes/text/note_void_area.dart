import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Takes the void under the last line of a note that is being written as the end
/// of its text: a press there takes the caret to it, or selects up to it with
/// Shift, and a drag from there selects back. What is over the text is of the
/// field.
class NoteVoidArea extends StatefulWidget {
  /// Creates it around the text of [controller], which is [child].
  const NoteVoidArea({
    required this.controller,
    required this.focusNode,
    required this.editableKey,
    required this.child,
    super.key,
  });

  /// The text of the note.
  final NoteTextController controller;

  /// The focus of the field.
  final FocusNode focusNode;

  /// Reaches the text on the screen.
  final GlobalKey<EditableTextState> editableKey;

  /// The field, at the top of the room.
  final Widget child;

  @override
  State<NoteVoidArea> createState() => _NoteVoidAreaState();
}

class _NoteVoidAreaState extends State<NoteVoidArea> {
  // Where what the mouse selects begins. Null: it went down over the text.
  int? _base;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _base = null,
      onPointerMove: (event) => _drag(event.position),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: (details) => _press(details.globalPosition),
        child: widget.child,
      ),
    );
  }

  void _press(Offset position) {
    if (!_isVoid(position)) {
      return;
    }
    final NoteVoidArea(:controller, :focusNode) = widget;
    final before = controller.selection.baseOffset;
    controller.placeCaret();
    if (HardwareKeyboard.instance.isShiftPressed) {
      controller.selection = controller.selection.copyWith(baseOffset: before);
    }
    _base = controller.selection.baseOffset;
    focusNode.requestFocus();
  }

  void _drag(Offset position) {
    final text = widget.editableKey.currentState?.renderEditable;
    if (_base case final base? when text != null) {
      widget.controller.selection = TextSelection(
        baseOffset: base,
        extentOffset: _isVoid(position)
            ? widget.controller.text.length
            : text.getPositionForPoint(position).offset,
      );
    }
  }

  bool _isVoid(Offset position) {
    final text = widget.editableKey.currentState?.renderEditable;
    if (text == null) {
      return false;
    }
    final foot =
        text.size.height + NoteTextStyle(TerminalTheme.of(context)).endRoom;
    return text.globalToLocal(position).dy > foot;
  }
}
