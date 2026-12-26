import 'package:terminasks/ui/board/keys/board_command.dart';

/// What a [command] asks for, in words. Null when it is null.
String? wordsOf(BoardCommand? command) {
  return switch (command) {
    null => null,
    MoveCursor(:final move) => 'cursor ${move.name}',
    GoDays(:final count) => 'days $count',
    GoToWeekday(:final weekday) => 'weekday $weekday',
    MoveTask(:final isForward) => isForward ? 'task on' : 'task back',
    ToggleTask() => 'toggle',
    EditTask() => 'edit',
    NewTask() => 'new',
    AskToDelete() => 'delete',
    GoToToday() => 'today',
    Search() => 'search',
    FilterByCategory() => 'category',
    ClearFilters() => 'clear',
    ToggleNotes() => 'notes',
    SwitchTone() => 'tone',
    SwitchSound() => 'sound',
    ShowHelp() => 'help',
    OpenCommandLine() => 'command',
    LetGo() => 'let go',
    SizeHours() || RestoreAgenda() => 'size',
    SwitchView(:final isForward) => isForward ? 'view on' : 'view back',
  };
}
