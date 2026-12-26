import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/command/command_hints.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import 'oracle_categories.dart';
import 'oracle_file.dart';
import 'oracle_tasks.dart';

/// A line of text that today's app read, with the categories it had then. The
/// answer is the text of the error, or the title, the hours, the priority and
/// the category of the task.
typedef OracleQuickLine = ({
  String text,
  List<Category> categories,
  Object answer,
});

/// The lines of `command_rules.json` that today's app read as a task.
List<OracleQuickLine> oracleQuickLines() {
  final file = _rules();
  final categories = oracleCategories(file['categories']);
  return [
    for (final entry in oracleEntries(file['quickTasks']))
      (
        text: entry['text'] as String,
        categories: entry['hasNoCategories'] == true ? const [] : categories,
        answer: entry['error'] as String? ?? _task(entry['draft']),
      ),
  ];
}

/// The fonts of today's app, in its order: what is typed for each one, and its
/// name.
List<({String code, String name})> oracleFonts() {
  return [
    for (final entry in oracleEntries(_rules()['fonts']))
      (code: entry['code'] as String, name: entry['name'] as String),
  ];
}

/// The commands of today's app, in its order.
List<({String code, String usage, String note})> oracleCommands() {
  return [
    for (final entry in oracleEntries(_rules()['commands']))
      (
        code: entry['name'] as String,
        usage: entry['usage'] as String,
        note: entry['note'] as String,
      ),
  ];
}

/// What today's app suggested for a line, in the tone and the font it had.
List<({String text, Tone tone, AppFont font, List<CommandHint> rows})>
oracleHints() {
  return [
    for (final entry in oracleEntries(_rules()['hints']))
      (
        text: entry['text'] as String,
        tone: Tone.values.byName(entry['tone'] as String),
        font: AppFont.values.byName(entry['font'] as String),
        rows: [
          for (final row in oracleEntries(entry['rows']))
            (
              name: row['name'] as String,
              note: row['note'] as String,
              isChosen: row['isChosen'] as bool,
            ),
        ],
      ),
  ];
}

/// What today's app left in the line when Tab was pressed.
List<({String text, String result})> oracleCompletions() {
  return [
    for (final entry in oracleEntries(_rules()['completions']))
      (text: entry['text'] as String, result: entry['result'] as String),
  ];
}

/// The days that today's app read, null where the text was no day.
List<({String text, Day openDay, Day today, Day? result})> oracleTypedDays() {
  return [
    for (final entry in oracleEntries(_rules()['days']))
      (
        text: entry['text'] as String,
        openDay: oracleDay(entry['openDay']),
        today: oracleDay(entry['today']),
        result: oracleDayOrNull(entry['result']),
      ),
  ];
}

/// The views that today's app read, null where the text was no view.
List<({String text, AppView? result})> oracleTypedViews() {
  return [
    for (final entry in oracleEntries(_rules()['views']))
      (
        text: entry['text'] as String,
        result: switch (entry['result']) {
          final String name => AppView.values.byName(name),
          _ => null,
        },
      ),
  ];
}

/// What today's app had on screen when it ran the commands.
({Day today, Day openDay, List<Category> categories}) oracleCommandScene() {
  final file = _rules();
  return (
    today: oracleDay(file['today']),
    openDay: oracleDay(file['openDay']),
    categories: oracleCategories(file['categories']),
  );
}

/// A command that today's app ran: what was typed, what was on screen and in
/// use, what was asked for, with which value, what the status bar told and for
/// how long, and what was played.
typedef OracleRun = ({
  String text,
  AppView view,
  AppFont font,
  Tone tone,
  bool isSoundOn,
  String? request,
  Object? value,
  String? notice,
  bool isError,
  Duration duration,
  List<AppSound> sounds,
});

/// The commands that today's app ran.
List<OracleRun> oracleRuns() {
  return [
    for (final entry in oracleEntries(_rules()['runs']))
      _run(entry, notice: entry['notice'] as Map<String, Object?>?),
  ];
}

OracleRun _run(
  Map<String, Object?> entry, {
  required Map<String, Object?>? notice,
}) {
  return (
    text: entry['text'] as String,
    view: AppView.values.byName(entry['view'] as String? ?? 'board'),
    font: AppFont.values.byName(entry['font'] as String? ?? 'geist'),
    tone: Tone.values.byName(entry['tone'] as String? ?? 'dark'),
    isSoundOn: entry['isSoundOn'] as bool? ?? true,
    request: entry['request'] as String?,
    value: entry['value'],
    notice: notice?['text'] as String?,
    isError: notice?['isError'] as bool? ?? false,
    duration: Duration(milliseconds: notice?['milliseconds'] as int? ?? 0),
    sounds: [
      for (final sound in entry['sounds'] as List<Object?>)
        // After the plus sign, how much later it plays.
        AppSound.values.byName((sound as String).split('+').first),
    ],
  );
}

Map<String, Object?> _rules() {
  return readOracleFile('command_rules.json') as Map<String, Object?>;
}

Object _task(Object? json) {
  final fields = json as Map<String, Object?>;
  return (
    title: fields['title'] as String,
    start: oracleTime(fields['startTime']),
    end: oracleTime(fields['endTime']),
    priority: oraclePriority(fields['priority']),
    categoryId: fields['categoryId'] as String?,
  );
}
