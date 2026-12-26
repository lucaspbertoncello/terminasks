import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/text/note_field_actions.dart';
import 'package:terminasks/ui/notes/text/note_page_steps.dart';
import 'package:terminasks/ui/shared/keys/is_command_pressed.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';

/// Answers the keys of the field of a note that no other field has. The others
/// are of the text.
final class NoteFieldKeys {
  /// Creates the answers of the field of [_actions], which is on the screen in
  /// [field].
  NoteFieldKeys(
    this._actions,
    GlobalKey<EditableTextState> field, {
    required this._onEscape,
  }) : _pages = NotePageSteps(field);

  final NoteFieldActions _actions;
  final NotePageSteps _pages;
  final VoidCallback _onEscape;

  /// Answers [event], and says whether it goes on to who is around.
  KeyEventResult hear(KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    final isUsed = isEnter(event) ? _hearEnter(event) : _hearOther(event);
    return isUsed ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  bool _hearEnter(KeyEvent event) {
    if (!isCommandPressed()) {
      return !HardwareKeyboard.instance.isShiftPressed &&
          _actions.goOnWithList();
    }
    // Holding the keys turns the box once, and never breaks the line.
    if (event is KeyDownEvent) {
      _actions.turnBox();
    }
    return true;
  }

  bool _hearOther(KeyEvent event) {
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _onEscape();
      return true;
    }
    return _pages.handle(event);
  }
}
