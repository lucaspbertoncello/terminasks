import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';
import 'package:terminasks/ui/shared/scroll/scroll_keys.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// Takes the caret of a note up and down by a page, with the text, as in a
/// browser. On its own, Flutter would go to the ends: the field is as high as
/// all of its text, and who is around it scrolls.
final class NotePageSteps {
  /// Creates the steps in the text that is on the screen in [_field].
  NotePageSteps(this._field);

  final GlobalKey<EditableTextState> _field;

  // Keeps the column through the lines that are shorter, while nothing else
  // moves the caret.
  VerticalCaretMovementRun? _run;
  TextSelection? _reached;

  /// Walks when [event] is of one of the two keys. With Shift, it selects.
  bool handle(KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    final isForward = event.logicalKey == LogicalKeyboardKey.pageDown;
    if ((!isForward && event.logicalKey != LogicalKeyboardKey.pageUp) ||
        hasCommandKey(keyboard.logicalKeysPressed)) {
      return false;
    }
    _walk(isForward: isForward, isSelecting: keyboard.isShiftPressed);
    return true;
  }

  void _walk({required bool isForward, required bool isSelecting}) {
    final field = _field.currentState;
    final place = _field.currentContext;
    final scroll = place == null ? null : Scrollable.maybeOf(place)?.position;
    if (field == null || scroll == null) {
      return;
    }
    const line = TerminalTypography.bodyLine;
    final page = scroll.viewportDimension * ScrollKeys.page;
    final steps = max(1, page ~/ line);
    final TextEditingValue(:text, :selection) = field.textEditingValue;
    final run = _runFrom(selection, field.renderEditable);
    var walked = 0;
    while (walked < steps &&
        (isForward ? run.moveNext() : run.movePrevious())) {
      walked++;
    }
    // From the last line there is only its end to go to, and the same upwards.
    final reached = switch (walked) {
      0 => TextPosition(offset: isForward ? text.length : 0),
      _ => run.current,
    };
    final after = isSelecting
        ? selection.extendTo(reached)
        : TextSelection.fromPosition(reached);
    final way = isForward ? steps * line : -steps * line;
    scroll.jumpTo(
      (scroll.pixels + way).clamp(
        scroll.minScrollExtent,
        scroll.maxScrollExtent,
      ),
    );
    field.userUpdateTextEditingValue(
      field.textEditingValue.copyWith(selection: after),
      SelectionChangedCause.keyboard,
    );
    _run = run;
    _reached = after;
  }

  VerticalCaretMovementRun _runFrom(TextSelection now, RenderEditable text) {
    final run = _run;
    return run != null && run.isValid && now == _reached
        ? run
        : text.startVerticalCaretMovement(now.extent);
  }
}
