import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/week/week_layout.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

import '../../../support/look/today_look.dart';

// Thursday, from Monday.
const int _today = 3;

void main() {
  test('each box starts and ends within half a pixel of today', () {
    final look = TodayLook.read('board');
    final left = look.parts['weekPrevious']!.rect.left;
    final layout = _layout(todayIndex: _today);
    final places = {
      'weekPrevious': layout.previous,
      for (final (index, tab) in layout.tabs.indexed)
        'day:2026-12-${21 + index}': tab,
      'weekNext': layout.next,
    };

    for (final MapEntry(key: path, value: place) in places.entries) {
      final today = look.parts[path]!.rect.shift(Offset(-left, 0));
      // Both measures have their own rounding.
      expect(place.left, closeTo(today.left, 0.55), reason: path);
      expect(
        place.left + place.width,
        closeTo(today.right, 0.55),
        reason: path,
      );
    }
    expect(layout.width, 670);
  });

  test('the room between the tabs does not add up an error', () {
    final layout = _layout(todayIndex: null);

    for (var index = 1; index < layout.tabs.length; index++) {
      final before = layout.tabs[index - 1];
      final gap = layout.tabs[index].left - before.left - before.width;
      expect(gap, 2, reason: 'before tab $index');
    }
  });

  test('compact, the whole week with today takes 380 px', () {
    expect(_layout(todayIndex: _today, isCompact: true).width, 380);
  });
}

WeekLayout _layout({required int? todayIndex, bool isCompact = false}) {
  final theme = TerminalThemeData(
    tone: Tone.dark,
    pixelRatio: 1,
    isMotionReduced: false,
  );
  return WeekLayout(
    theme.metrics,
    todayIndex: todayIndex,
    isCompact: isCompact,
  );
}
