import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/look/agenda_state.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_agenda.dart';

/// The pixels that the line of now paints: the ones that change from a moment
/// of the same day before the first hour, when there is no line.
Future<Set<(int, int)>> _paintedAt(
  WidgetTester tester,
  AgendaState state,
  DateTime now,
) async {
  // The same day, so that the star of today stays where it is.
  final early = DateTime(now.year, now.month, now.day, 5);
  await pumpAgenda(tester, state, now: early);
  final before = await capturePixels(tester);
  await pumpAgenda(tester, state, now: now);
  final after = await capturePixels(tester);
  return {
    for (var x = 0; x < after.width; x++)
      for (var y = 0; y < after.height; y++)
        if (before.at(x, y) != after.at(x, y)) (x, y),
  };
}

void main() {
  testWidgets('the line of now goes across today, over the blocks, with a ball '
      'at its start', (tester) async {
    final state = agendaState('agenda');

    final painted = await _paintedAt(tester, state, state.scene.now);

    final line = {for (var x = 805; x <= 1196; x++) (x, 899)};
    expect(painted.difference(line).every(_isInBall), isTrue);
    expect(painted, containsAll(line));
    final ball = painted.where(_isInBall);
    expect({for (final (x, _) in ball) x}, {802, 803, 804, 805, 806, 807});
    expect({for (final (_, y) in ball) y}, {896, 897, 898, 899, 900, 901});

    final photo = await capturePixels(tester);
    final accent = clayPalette(Tone.dark).accent;
    // Over a block and over the ground of the day.
    for (final (x, y) in [(900, 899), (1100, 899), (1196, 899), (805, 899)]) {
      final color = photo.at(x, y);
      expect(isCloseColor(color, accent, 1), isTrue, reason: 'at ($x, $y)');
    }
  });

  testWidgets('the line of now takes no press: it reaches the block under it', (
    tester,
  ) async {
    final state = agendaState('agenda');
    await pumpAgenda(tester, state);
    // The middle of the only row of the line.
    const row = 899.5;
    final under =
        [
          for (final block in agendaWeekOf(state).days[3].blocks)
            find.byKey(ValueKey('block:${block.task.id}')),
        ].firstWhere((block) {
          final rect = tester.getRect(block);
          return rect.top < row && rect.bottom > row;
        });

    final hit = tester.hitTestOnBinding(
      Offset(tester.getCenter(under).dx, row),
    );

    expect(
      hit.path.map((entry) => entry.target),
      contains(tester.renderObject(under)),
    );
  });

  for (final (name, now) in [
    ('before the first hour', DateTime(2026, 12, 24, 5, 59)),
    ('in another week', DateTime(2026, 12, 31, 14, 36)),
  ]) {
    testWidgets('$name there is no line', (tester) async {
      final state = agendaState('agenda');

      expect(await _paintedAt(tester, state, now), isEmpty);
    });
  }
}

bool _isInBall((int, int) pixel) {
  final (x, y) = pixel;
  return x >= 802 && x <= 807 && y >= 896 && y <= 901;
}
