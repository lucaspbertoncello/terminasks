import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/command/command_request.dart';
import 'package:terminasks/domain/command/read_command.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/views/app_view.dart';

import '../../support/oracle/oracle_commands.dart';
import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_tasks.dart';

final _scene = oracleCommandScene();

void main() {
  final runs = oracleRuns();

  test('there are 101 commands that were measured to compare with', () {
    expect(runs, hasLength(101));
  });

  for (final (index, run) in runs.indexed) {
    test('command $index, "${run.text}", asks as today', () {
      expect(_answerOf(_read(run.text), run), _expectedOf(run));
    });
  }

  for (final text in ['som', 'ver', 'modo', 'fonte', 'fonte  ']) {
    test('"$text" leaves the choice to who does it', () {
      final isLeft = switch (_read(text)) {
        SoundRequest(:final isOn) => isOn == null,
        ViewRequest(:final view) => view == null,
        ToneRequest(:final tone) => tone == null,
        FontRequest(:final font) => font == null,
        _ => false,
      };

      expect(isLeft, isTrue);
    });
  }

  for (final typed in ['heatmap', 'h', 'mapa', 'ano']) {
    test('"ver $typed" is refused while there is no heatmap', () {
      final request = _read('ver $typed');

      expect(
        (request as RefusedRequest).text,
        'E475: visualização desconhecida: $typed',
      );
    });
  }

  for (final (text, refusal) in [
    ('fonte IBMé', 'E186: fonte não encontrada: IBMé'),
    ('ver Mês', 'E475: visualização desconhecida: Mês'),
    ('tema Azúl', 'E185: tema não encontrado: Azúl · por enquanto só argila'),
    ('modo Médio', 'E187: modo desconhecido: Médio · use claro ou escuro'),
  ]) {
    test('"$text" is refused with what was typed, as it was typed', () {
      expect((_read(text) as RefusedRequest).text, refusal);
    });
  }

  for (final text in ['som 10', 'som x desl', 'som ligado não']) {
    test('"$text" does not start with a word that turns the sound off', () {
      expect((_read(text) as SoundRequest).isOn, isTrue);
    });
  }

  for (final text in ['ver agenda', 'ver ag']) {
    test('"$text" asks for the agenda, not for the next view', () {
      expect((_read(text) as ViewRequest).view, AppView.agenda);
    });
  }

  test(
    'a day of the month is of the open month, not of the month of today',
    () {
      final request = readCommand(
        'dia 5',
        openDay: Day(2027, 4, 10),
        today: Day(2026, 12, 24),
        categories: _scene.categories,
      );

      expect((request as OpenDayRequest).day, Day(2027, 4, 5));
    },
  );

  test('a new task is of the open day, with no description', () {
    final draft = (_read('nova a') as AddTaskRequest).draft;

    expect((draft.day, draft.description), (_scene.openDay, ''));
  });

  test('a title that is too long is refused as the line tells it', () {
    final request = _read('nova ${'a' * 91}');

    expect((request as RefusedRequest).text, 'use até 90 letras no título');
  });
}

CommandRequest? _read(String text) {
  return readCommand(
    text,
    openDay: _scene.openDay,
    today: _scene.today,
    categories: _scene.categories,
  );
}

// What the oracle says that was asked for.
Object? _expectedOf(OracleRun run) {
  final value = run.value;
  return switch (run.request) {
    null => null,
    'refuse' => ('refuse', run.notice),
    'addTask' => ('addTask', _taskOf(value as Map<String, Object?>)),
    'openDay' => ('openDay', oracleDay(value)),
    // Today's app tells that there is only one when none was named.
    'showScheme' => ('showScheme', run.notice == 'tema: argila'),
    final request => (request, value),
  };
}

// The same shape, from the request. A choice left open is made as the screen
// will: the next one, or the other one, of what is in use.
Object? _answerOf(CommandRequest? request, OracleRun run) {
  return switch (request) {
    null => null,
    RefusedRequest(:final text) => ('refuse', text),
    AddTaskRequest(:final draft) => (
      'addTask',
      (
        title: draft.title,
        day: draft.day,
        start: draft.times.start,
        end: draft.times.end,
        priority: draft.priority,
        categoryId: draft.categoryId,
      ),
    ),
    OpenDayRequest(:final day) => ('openDay', day),
    SchemeRequest(:final isNamed) => ('showScheme', isNamed),
    SoundRequest(:final isOn) => ('setSound', isOn ?? !run.isSoundOn),
    CategoriesRequest() => ('openCategories', null),
    NotesRequest() => ('toggleNotes', null),
    RoutinesRequest() => ('openRoutines', null),
    // The app starts on the board, so the next view is the agenda.
    ViewRequest(:final view) => ('showView', (view ?? AppView.agenda).name),
    FontRequest(:final font) => ('setFont', (font ?? run.font.next).code),
    ToneRequest(:final tone) => (
      'setTone',
      (tone ?? run.tone.opposite) == Tone.light ? 'light' : 'dark',
    ),
    BackupsRequest() => ('openBackups', null),
    HelpRequest() => ('openHelp', null),
  };
}

Object _taskOf(Map<String, Object?> value) {
  return (
    title: value['title'] as String,
    day: oracleDay(value['day']),
    start: oracleTime(value['startTime']),
    end: oracleTime(value['endTime']),
    priority: oraclePriority(value['priority']),
    categoryId: value['categoryId'] as String?,
  );
}
