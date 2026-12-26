import 'package:flutter/services.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/keys/board_command.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';

// By what they write, since each keyboard has them in other keys. A capital is
// another command.
const Map<String, BoardCommand> _byCharacter = {
  'j': MoveCursor(CursorMove.down),
  'k': MoveCursor(CursorMove.up),
  'h': MoveCursor(CursorMove.left),
  'l': MoveCursor(CursorMove.right),
  'g': MoveCursor(CursorMove.first),
  'G': MoveCursor(CursorMove.last),
  'H': MoveTask(isForward: false),
  'L': MoveTask(isForward: true),
  'x': ToggleTask(),
  'e': EditTask(),
  'n': NewTask(),
  'a': NewTask(),
  'd': AskToDelete(),
  '[': GoDays(-1),
  ']': GoDays(1),
  '{': GoDays(-DateTime.daysPerWeek),
  '}': GoDays(DateTime.daysPerWeek),
  '1': GoToWeekday(1),
  '2': GoToWeekday(2),
  '3': GoToWeekday(3),
  '4': GoToWeekday(4),
  '5': GoToWeekday(5),
  '6': GoToWeekday(6),
  '7': GoToWeekday(7),
  't': GoToToday(),
  '/': Search(),
  'f': FilterByCategory(),
  'F': ClearFilters(),
  'b': ToggleNotes(),
  '+': SizeHours(1),
  '=': SizeHours(1),
  '-': SizeHours(-1),
  '_': SizeHours(-1),
  '0': RestoreAgenda(),
  'v': SwitchView(isForward: true),
  'V': SwitchView(isForward: false),
  'c': SwitchTone(),
  'm': SwitchSound(),
  '?': ShowHelp(),
  ':': OpenCommandLine(),
};

final Map<LogicalKeyboardKey, BoardCommand> _byKey = {
  LogicalKeyboardKey.arrowDown: const MoveCursor(CursorMove.down),
  LogicalKeyboardKey.arrowUp: const MoveCursor(CursorMove.up),
  LogicalKeyboardKey.arrowLeft: const MoveCursor(CursorMove.left),
  LogicalKeyboardKey.arrowRight: const MoveCursor(CursorMove.right),
  LogicalKeyboardKey.enter: const EditTask(),
  LogicalKeyboardKey.numpadEnter: const EditTask(),
  LogicalKeyboardKey.space: const ToggleTask(),
  LogicalKeyboardKey.delete: const AskToDelete(),
  LogicalKeyboardKey.escape: const LetGo(),
};

final Map<LogicalKeyboardKey, BoardCommand> _byKeyWithShift = {
  LogicalKeyboardKey.arrowLeft: const MoveTask(isForward: false),
  LogicalKeyboardKey.arrowRight: const MoveTask(isForward: true),
  LogicalKeyboardKey.semicolon: const OpenCommandLine(),
};

/// What [event] asks of the board with the [pressed] keys down and [view] on
/// screen, or null when it asks for nothing.
BoardCommand? boardCommandOf(
  KeyEvent event, {
  required Set<LogicalKeyboardKey> pressed,
  required AppView view,
}) {
  if (_byCharacter[typedCharacter(event, pressed: pressed)]
      case final command?) {
    final isOfAnother = switch (view) {
      AppView.board => command.isOfAgenda,
      AppView.agenda => command.isOfFilters,
      AppView.heatmap => command.isOfAgenda || command.isOfFilters,
    };
    return isOfAnother ? null : command;
  }
  if (hasCommandKey(pressed)) {
    return null;
  }
  final hasShift = LogicalKeyboardKey.collapseSynonyms(pressed)
      .contains(LogicalKeyboardKey.shift);
  return (hasShift ? _byKeyWithShift[event.logicalKey] : null) ??
      _byKey[event.logicalKey];
}
