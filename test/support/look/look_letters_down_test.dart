import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import 'drawn_part.dart';
import 'look_differences.dart';
import 'pump_look.dart';
import 'today_look.dart';

const String _title = 'card:run/title';

final TodayLook _look = TodayLook.read('board');

/// What differs in the title of the finished card when its letters stand
/// [drawnDown] rows lower and had to stand [expectedDown] lower, or on any row
/// when it is null.
Future<List<String>> _differences(
  WidgetTester tester, {
  required double drawnDown,
  required int? expectedDown,
  Offset shift = Offset.zero,
}) async {
  await pumpLook(
    tester,
    _look,
    KeyedSubtree(
      key: const ValueKey('card:run'),
      child: DrawnPart(_look, _title, lettersDown: drawnDown),
    ),
    at: _look.parts[_title]!.rect.shift(shift),
    tone: Tone.dark,
  );
  return lookDifferences(
    tester,
    _look,
    tone: Tone.dark,
    covers: (path) => path == _title,
    shiftOf: (_) => shift,
    lettersDownOf: (path) => path == _title ? expectedDown : 0,
  );
}

void main() {
  for (final shift in const [Offset.zero, Offset(-138, 4)]) {
    testWidgets('letters that stand as much lower as they had to do not '
        'differ, with the part $shift away', (tester) async {
      final differences = await _differences(
        tester,
        drawnDown: 1,
        expectedDown: 1,
        shift: shift,
      );

      expect(differences, isEmpty);
    });
  }

  for (final (drawn, row) in const [(0.0, 295), (2.0, 297)]) {
    testWidgets('letters $drawn px lower differ when they had to be 1 px '
        'lower', (tester) async {
      final differences = await _differences(
        tester,
        drawnDown: drawn,
        expectedDown: 1,
      );

      expect(differences, ['$_title: letters stand on row $row, not 296']);
    });
  }

  testWidgets('letters whose row tells nothing may stand on any', (
    tester,
  ) async {
    final differences = await _differences(
      tester,
      drawnDown: 2,
      expectedDown: null,
    );

    expect(differences, isEmpty);
  });
}
