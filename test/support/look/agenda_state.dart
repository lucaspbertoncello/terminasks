import 'dart:convert';

import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../oracle/oracle_file.dart';
import 'routine_scene.dart';
import 'today_look.dart';

/// One state of `agenda_look.json`: what was measured, what was saved then,
/// the day that was open and how the agenda was left.
typedef AgendaState = ({
  TodayLook look,
  RoutineScene scene,
  Day openDay,
  AgendaSize size,
  double scroll,
  int firstHour,
});

/// Reads the state [name] of `agenda_look.json`, such as `agenda`.
AgendaState agendaState(String name) {
  const fileName = 'agenda_look.json';
  final file = readOracleFile(fileName) as Map<String, Object?>;
  final states = file['states'] as Map<String, Object?>;
  final look = TodayLook.read(name, file: fileName);
  final state = states[name] as Map<String, Object?>;
  final week = oracleEntries(file['weeks'])
      .singleWhere((week) => week['name'] == state['week']);
  final widths = state['dayWidths'];
  return (
    look: look,
    scene: sceneOf(file, week: week),
    openDay: oracleDay(state['openDay']),
    size: AgendaSize.fromSaved(
      hourHeight: state['hourHeight']?.toString(),
      dayWidths: widths == null ? null : jsonEncode(widths),
    ),
    scroll: (state['scroll'] as num).toDouble(),
    firstHour: state['firstHour'] as int,
  );
}

/// What the agenda shows in [state].
AgendaWeek agendaWeekOf(AgendaState state) {
  return agendaWeek(
    tasksOfScene(state.scene, state.openDay),
    openDay: state.openDay,
    today: Day.of(state.scene.now),
  );
}
