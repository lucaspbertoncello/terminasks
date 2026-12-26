import 'package:terminasks/domain/board/cursor_move.dart';

/// What a key asks of the board.
sealed class BoardCommand {
  /// Creates a command.
  const BoardCommand();

  /// Whether it is done again for as long as the key is held.
  bool get mayRepeat => false;

  /// Whether it is for the filters, which only the board has.
  bool get isOfFilters => false;

  /// Whether it is for the size of the hours, which only the agenda has.
  bool get isOfAgenda => false;
}

/// Goes from the selected card to another one, or, on the heatmap, from the
/// open day to another one.
final class MoveCursor extends BoardCommand {
  /// Creates the command that goes by [move].
  const MoveCursor(this.move);

  /// Where to go.
  final CursorMove move;

  @override
  bool get mayRepeat => true;
}

/// Opens a day by how far it is from the open one.
final class GoDays extends BoardCommand {
  /// Creates the command that goes [count] days on, or back when it is
  /// negative.
  const GoDays(this.count);

  /// How many days there are from the open one.
  final int count;

  @override
  bool get mayRepeat => true;
}

/// Opens a day of the week that is open.
final class GoToWeekday extends BoardCommand {
  /// Creates the command that opens [weekday], from 1, Monday, to 7.
  const GoToWeekday(this.weekday);

  /// The day of the week, numbered as in `DateTime`.
  final int weekday;
}

/// Opens today.
final class GoToToday extends BoardCommand {
  /// Creates the command.
  const GoToToday();
}

/// What acts on the selected task.
sealed class TaskCommand extends BoardCommand {
  /// Creates a command.
  const TaskCommand();
}

/// Takes the selected task to the column beside.
final class MoveTask extends TaskCommand {
  /// Creates the command that goes to the next column, or to the one before
  /// when it is not [isForward].
  const MoveTask({required this.isForward});

  /// Whether it goes to the next column.
  final bool isForward;
}

/// Completes the selected task, or reopens it.
final class ToggleTask extends TaskCommand {
  /// Creates the command.
  const ToggleTask();
}

/// Opens the form of the selected task, or, on the heatmap, goes to the board.
final class EditTask extends TaskCommand {
  /// Creates the command.
  const EditTask();
}

/// Opens the form of a new task.
final class NewTask extends BoardCommand {
  /// Creates the command.
  const NewTask();
}

/// Asks whether to delete the selected task.
final class AskToDelete extends TaskCommand {
  /// Creates the command.
  const AskToDelete();
}

/// Goes to the search.
final class Search extends BoardCommand {
  /// Creates the command.
  const Search();

  @override
  bool get isOfFilters => true;
}

/// Opens the list of the categories in the filters.
final class FilterByCategory extends BoardCommand {
  /// Creates the command.
  const FilterByCategory();

  @override
  bool get isOfFilters => true;
}

/// Takes every filter away.
final class ClearFilters extends BoardCommand {
  /// Creates the command.
  const ClearFilters();

  @override
  bool get isOfFilters => true;
}

/// Puts another view on screen, going around them.
final class SwitchView extends BoardCommand {
  /// Creates the command that goes to the next view, or to the one before when
  /// it is not [isForward].
  const SwitchView({required this.isForward});

  /// Whether it goes to the next view.
  final bool isForward;
}

/// Makes the hours of the agenda taller or shorter.
final class SizeHours extends BoardCommand {
  /// Creates the command that makes them [steps] taller, or shorter when it is
  /// negative.
  const SizeHours(this.steps);

  /// How many steps there are to the new height.
  final int steps;

  @override
  bool get mayRepeat => true;

  @override
  bool get isOfAgenda => true;
}

/// Goes back to the standard size of the agenda.
final class RestoreAgenda extends BoardCommand {
  /// Creates the command.
  const RestoreAgenda();

  @override
  bool get isOfAgenda => true;
}

/// Opens the panel of the notes, or closes it.
final class ToggleNotes extends BoardCommand {
  /// Creates the command.
  const ToggleNotes();
}

/// Turns dark into light, and back.
final class SwitchTone extends BoardCommand {
  /// Creates the command.
  const SwitchTone();
}

/// Turns the sound on, and off.
final class SwitchSound extends BoardCommand {
  /// Creates the command.
  const SwitchSound();
}

/// Opens the help.
final class ShowHelp extends BoardCommand {
  /// Creates the command.
  const ShowHelp();
}

/// Opens the command line.
final class OpenCommandLine extends BoardCommand {
  /// Creates the command.
  const OpenCommandLine();
}

/// Leaves no card selected.
final class LetGo extends BoardCommand {
  /// Creates the command.
  const LetGo();
}
