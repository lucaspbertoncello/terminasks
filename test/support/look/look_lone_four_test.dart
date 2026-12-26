import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import 'drawn_part.dart';
import 'look_differences.dart';
import 'pump_look.dart';
import 'today_look.dart';

final TodayLook _look = TodayLook.read('heatmap', file: 'heatmap_look.json');

/// What differs in the count of [line] when it stands [down] px lower than
/// today, or says [text].
Future<List<String>> _differences(
  WidgetTester tester,
  String line, {
  double down = 0,
  String? text,
}) async {
  final path = '$line/count';
  await pumpLook(
    tester,
    _look,
    KeyedSubtree(
      key: ValueKey(line),
      child: DrawnPart(_look, path, lettersDown: down, text: text),
    ),
    at: _look.parts[path]!.rect,
    tone: Tone.dark,
  );
  return lookDifferences(
    tester,
    _look,
    tone: Tone.dark,
    covers: (compared) => compared == path,
  );
}

void main() {
  testWidgets('a lone 4 may stand on any row: each system draws its foot in '
      'its own way', (tester) async {
    expect(_look.parts['categoryRow:3/count']?.text, '4');

    // The file has the row of its bar, 2 px above its foot.
    for (final down in [0.0, 4.0]) {
      expect(await _differences(tester, 'categoryRow:3', down: down), isEmpty);
    }
  });

  testWidgets('it still has to be a 4', (tester) async {
    expect(await _differences(tester, 'categoryRow:3', text: '7'), [
      'categoryRow:3/count: text is "7", not "4"',
    ]);
  });

  testWidgets('another number stands on its own row', (tester) async {
    expect(_look.parts['categoryRow:0/count']?.text, isNot('4'));

    expect(await _differences(tester, 'categoryRow:0', down: 2), [
      startsWith('categoryRow:0/count: letters stand on row '),
    ]);
  });
}
