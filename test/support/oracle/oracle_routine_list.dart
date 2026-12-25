import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';

import '../look/today_look.dart';
import 'oracle_file.dart';
import 'oracle_routines.dart';

/// What the list of the fixed tasks of today app shows: the day it was measured
/// on, the parts it was given and, from top to bottom, the line under the title
/// of each routine.
typedef OracleRoutineList = ({
  Day today,
  List<RoutinePart> parts,
  List<({String routineId, String line})> rows,
});

final RegExp _whenOfRow = RegExp(r'^routines/routine:(\w+)/when$');

/// The list of the state `routines` of `command_look.json`.
OracleRoutineList oracleRoutineList() {
  final look = readOracleFile('command_look.json') as Map<String, Object?>;
  final shown = TodayLook.read('routines', file: 'command_look.json').parts;
  return (
    today: Day.of(DateTime.parse(look['now'] as String)),
    parts: [for (final json in oracleEntries(look['parts'])) oraclePart(json)],
    // The file keeps the pieces in the order they are on screen.
    rows: [
      for (final MapEntry(key: name, value: piece) in shown.entries)
        if ((_whenOfRow.firstMatch(name)?.group(1), piece.text) case (
          final routineId?,
          final line?,
        ))
          (routineId: routineId, line: line),
    ],
  );
}
