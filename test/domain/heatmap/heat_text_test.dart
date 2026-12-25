import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/heatmap/heat_text.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_heatmap.dart';

void main() {
  test('a day is told as in today app', () {
    final cases = oracleHeat('labels');

    expect(cases, hasLength(16));
    for (final entry in cases) {
      final heatDay = HeatDay(
        total: entry['total'] as int,
        done: entry['done'] as int,
        minutes: entry['minutes'] as int,
        doneByCategory: const {},
      );

      expect(heatDayText(oracleDay(entry['day']), heatDay), entry['text']);
    }
  });

  test('a time is told in hours and minutes, and as 0h when there is none', () {
    expect(
      [
        for (final minutes in const [0, 45, 180, 150]) heatTimeText(minutes),
      ],
      ['0h', '45min', '3h', '2h30'],
    );
  });

  test('each stretch has the title of today app', () {
    final screens = oracleHeat('screens');

    expect(screens, hasLength(35));
    for (final screen in screens) {
      final unit = HeatUnit.values.byName(screen['unit'] as String);

      expect(stretchTitle(unit, oracleDay(screen['openDay'])), screen['title']);
    }
  });
}
