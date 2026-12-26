import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/views/app_view.dart';

/// What a command asks for. A null choice: the next one, or the other one.
sealed class CommandRequest {
  /// What every request is.
  const CommandRequest();
}

/// Asks for a new task.
final class AddTaskRequest extends CommandRequest {
  /// Asks for the task of [draft].
  const AddTaskRequest(this.draft);

  /// What was told of the task.
  final TaskDraft draft;
}

/// Asks to open a day.
final class OpenDayRequest extends CommandRequest {
  /// Asks to open [day].
  const OpenDayRequest(this.day);

  /// The day to open.
  final Day day;
}

/// Asks for the palette of colors, which is only told: there is one.
final class SchemeRequest extends CommandRequest {
  /// Asks for it; [isNamed] when its name was typed.
  const SchemeRequest({required this.isNamed});

  /// Whether the palette was named, or only asked about.
  final bool isNamed;
}

/// Asks to turn the sounds on or off.
final class SoundRequest extends CommandRequest {
  /// Asks for the sounds to be as [isOn] says.
  const SoundRequest({required this.isOn});

  /// Whether the sounds are to be on; null to turn them the other way.
  final bool? isOn;
}

/// Asks for the panel of the categories.
final class CategoriesRequest extends CommandRequest {
  /// Asks for it.
  const CategoriesRequest();
}

/// Asks to open the notes, or to close them.
final class NotesRequest extends CommandRequest {
  /// Asks for it.
  const NotesRequest();
}

/// Asks for the list of the fixed tasks.
final class RoutinesRequest extends CommandRequest {
  /// Asks for it.
  const RoutinesRequest();
}

/// Asks for another view of the tasks.
final class ViewRequest extends CommandRequest {
  /// Asks for [view].
  const ViewRequest(this.view);

  /// The view; null for the next one.
  final AppView? view;
}

/// Asks for another font.
final class FontRequest extends CommandRequest {
  /// Asks for [font].
  const FontRequest(this.font);

  /// The font; null for the next one.
  final AppFont? font;
}

/// Asks for the app to be dark or light.
final class ToneRequest extends CommandRequest {
  /// Asks for [tone].
  const ToneRequest(this.tone);

  /// The tone; null for the other one.
  final Tone? tone;
}

/// Asks for the panel of the copies of the data.
final class BackupsRequest extends CommandRequest {
  /// Asks for it.
  const BackupsRequest();
}

/// Asks for the help.
final class HelpRequest extends CommandRequest {
  /// Asks for it.
  const HelpRequest();
}

/// Asks for nothing: what was typed cannot be done.
final class RefusedRequest extends CommandRequest {
  /// Refuses, telling [text].
  const RefusedRequest(this.text);

  /// What the screen tells.
  final String text;
}
