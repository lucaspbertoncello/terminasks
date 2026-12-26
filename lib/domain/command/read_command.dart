import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/typed_day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/command/command_name.dart';
import 'package:terminasks/domain/command/command_request.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/scheme_name.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/plain_text/plain_text.dart';
import 'package:terminasks/domain/shared/words/words_of.dart';
import 'package:terminasks/domain/tasks/quick_add/quick_add.dart';
import 'package:terminasks/domain/views/typed_view.dart';

// The other word that names the palette.
const String _schemeAlias = 'claude';

final RegExp _turnsOff = RegExp('^(off|nao|0|desl)');

/// Reads [text] as a command, with the [openDay], the day of [today] and the
/// [categories] that there are. Null when there is nothing written.
CommandRequest? readCommand(
  String text, {
  required Day openDay,
  required Day today,
  required List<Category> categories,
}) {
  final words = wordsOf(text);
  if (words.isEmpty) {
    return null;
  }
  final [name, ...rest] = words;
  final argument = rest.join(' ');
  return switch (commandNamed(name)) {
    null => RefusedRequest('E492: comando desconhecido: $name'),
    CommandName.add => _addTask(argument, openDay, categories),
    CommandName.today => OpenDayRequest(today),
    CommandName.day => _openDay(argument, openDay: openDay, today: today),
    CommandName.scheme => _scheme(argument),
    CommandName.sound => _sound(argument),
    CommandName.categories => const CategoriesRequest(),
    CommandName.notes => const NotesRequest(),
    CommandName.routines => const RoutinesRequest(),
    CommandName.view => _view(argument),
    CommandName.font => _font(argument),
    CommandName.tone => _tone(argument),
    CommandName.backup => const BackupsRequest(),
    CommandName.help => const HelpRequest(),
  };
}

CommandRequest _addTask(String line, Day day, List<Category> categories) {
  return switch (readQuickAdd(line, day: day, categories: categories)) {
    QuickTask(:final draft) => AddTaskRequest(draft),
    // With no title, what helps is to tell how the command is written.
    QuickProblem(text: missingTitleText) => RefusedRequest(
      'uso: ${CommandName.add.usage} $addMarks',
    ),
    QuickProblem(:final text) => RefusedRequest(text),
  };
}

CommandRequest _openDay(
  String typed, {
  required Day openDay,
  required Day today,
}) {
  final day = parseTypedDay(typed, openDay: openDay, today: today);
  return day == null
      ? RefusedRequest('E474: data inválida: $typed')
      : OpenDayRequest(day);
}

CommandRequest _scheme(String typed) {
  final name = plainText(typed);
  if (name != _schemeAlias && !schemeName.startsWith(name)) {
    return RefusedRequest(
      'E185: tema não encontrado: $typed · por enquanto só $schemeName',
    );
  }
  return SchemeRequest(isNamed: typed.isNotEmpty);
}

CommandRequest _sound(String typed) {
  return SoundRequest(
    isOn: typed.isEmpty ? null : !_turnsOff.hasMatch(plainText(typed)),
  );
}

CommandRequest _view(String typed) {
  if (typed.isEmpty) {
    return const ViewRequest(null);
  }
  final view = viewNamed(typed);
  return view == null
      ? RefusedRequest('E475: visualização desconhecida: $typed')
      : ViewRequest(view);
}

CommandRequest _font(String typed) {
  if (typed.isEmpty) {
    return const FontRequest(null);
  }
  final font = fontStartingWith(typed);
  return font == null
      ? RefusedRequest(unknownFontText(typed))
      : FontRequest(font);
}

CommandRequest _tone(String typed) {
  if (typed.isEmpty) {
    return const ToneRequest(null);
  }
  final name = plainText(typed);
  if (name.startsWith('cl') || name == 'light' || name == 'white') {
    return const ToneRequest(Tone.light);
  }
  if (name.startsWith('es') || name == 'dark') {
    return const ToneRequest(Tone.dark);
  }
  return RefusedRequest(unknownToneText(typed));
}
