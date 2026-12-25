import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/shared/month_grid/month_head.dart';

import '../../../support/pump/pump_themed.dart';

void main() {
  testWidgets('the month is named between its two buttons of 28, with 8 '
      'under them', (tester) async {
    await pumpThemed(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 280,
          child: MonthHead(
            month: Day(2027, 1, 15),
            previous: const SizedBox.expand(key: ValueKey('before')),
            next: const SizedBox.expand(key: ValueKey('after')),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(MonthHead)), const Size(280, 36));
    expect(
      tester.getRect(find.byKey(const ValueKey('before'))),
      const Rect.fromLTWH(0, 0, 28, 28),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('after'))),
      const Rect.fromLTWH(252, 0, 28, 28),
    );
    final title = tester.getRect(find.text('janeiro de 2027'));
    expect(title.center.dx, moreOrLessEquals(140, epsilon: 0.6));
    expect(title.center.dy, moreOrLessEquals(14, epsilon: 0.6));
  });
}
