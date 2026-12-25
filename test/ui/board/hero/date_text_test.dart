import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/hero/date_text.dart';

import '../../../support/pump/pump_themed.dart';

void main() {
  testWidgets('the three lines are as wide as the widest', (tester) async {
    await _pump(tester, isToday: false);

    final weekday = tester.getSize(find.byKey(const ValueKey('weekday')));
    final month = tester.getSize(find.byKey(const ValueKey('month')));
    expect(weekday.width, month.width);
    expect(find.text('domingo'), findsOneWidget);
    expect(find.text('dezembro de 2026'), findsOneWidget);
    expect(find.text('hoje'), findsNothing);
  });

  testWidgets('today is said beside the weekday, and the clock under all', (
    tester,
  ) async {
    await _pump(tester, isToday: true);

    final weekday = tester.getRect(find.text('domingo'));
    final today = tester.getRect(find.text('hoje'));
    expect(today.left, greaterThan(weekday.right));
    expect(
      tester.getRect(find.text('a hora')).top,
      greaterThan(tester.getRect(find.text('dezembro de 2026')).bottom),
    );
  });
}

Future<void> _pump(WidgetTester tester, {required bool isToday}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: DateText(
        day: Day(2026, 12, 27),
        isToday: isToday,
        clock: const Text('a hora'),
      ),
    ),
  );
}
