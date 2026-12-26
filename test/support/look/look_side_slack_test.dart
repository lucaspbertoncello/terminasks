import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import 'drawn_part.dart';
import 'look_differences.dart';
import 'pump_look.dart';
import 'today_look.dart';

const String _title = 'card:run/title';

final TodayLook _look = TodayLook.read('board');

/// What differs in the title of the finished card, drawn [shift] away and
/// [extraSize] larger, when its sides may be 2 px beyond what others may.
Future<List<String>> _differences(
  WidgetTester tester, {
  Offset shift = Offset.zero,
  Offset extraSize = Offset.zero,
}) async {
  await pumpLook(
    tester,
    _look,
    KeyedSubtree(
      key: const ValueKey('card:run'),
      child: DrawnPart(_look, _title, extraSize: extraSize),
    ),
    at: _look.parts[_title]!.rect.shift(shift),
    tone: Tone.dark,
  );
  return lookDifferences(
    tester,
    _look,
    tone: Tone.dark,
    covers: (path) => path == _title,
    sideSlackOf: (path) => path == _title ? 2 : 0,
  );
}

void main() {
  for (final (what, shift, extraSize) in const [
    ('3 px to the right', Offset(3, 0), Offset.zero),
    ('3 px to the left', Offset(-3, 0), Offset.zero),
    ('3 px wider', Offset.zero, Offset(3, 0)),
  ]) {
    testWidgets('a part with a slack of 2 px may be $what', (tester) async {
      final differences = await _differences(
        tester,
        shift: shift,
        extraSize: extraSize,
      );

      expect(differences, isEmpty);
    });
  }

  for (final (shift, extraSize, line) in const [
    (Offset(4, 0), Offset.zero, 'left is 1511.00, not 1507.00'),
    (Offset.zero, Offset(4, 0), 'width is 373.00, not 369.00'),
    (Offset(0, 2), Offset.zero, 'top is 280.00, not 278.00'),
    (Offset.zero, Offset(0, 2), 'height is 26.00, not 24.00'),
  ]) {
    testWidgets('and still tells that $line', (tester) async {
      final differences = await _differences(
        tester,
        shift: shift,
        extraSize: extraSize,
      );

      expect(differences, ['$_title: $line']);
    });
  }
}
