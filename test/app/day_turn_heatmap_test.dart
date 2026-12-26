import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/motion/held_turn.dart';
import '../support/motion/last_minute.dart';

void main() {
  testWidgets('the year stays on the screen while the turn of a sunday is '
      'being saved: the agenda, where a block would be lost, only opens '
      'after it', (tester) async {
    final sunday = Day(2026, 12, 27);
    final (container, clock) = await pumpEndOf(
      tester,
      sunday,
      view: AppView.heatmap,
    );
    final gate = holdWrites(container);
    await passMidnight(tester, clock, sunday);
    final views = container.read(viewActionsProvider)..show(AppView.agenda);
    expect(container.openCode, sunday.code);
    expect(container.read(viewProvider), AppView.heatmap);

    gate.complete();
    await settleTurn(tester);
    expect(container.openCode, sunday.addDays(1).code);
    expect(container.toasts, [oneTurnedText]);
    views.show(AppView.agenda);
    expect(container.read(viewProvider), AppView.agenda);
    await letNoticesLeave(tester);
  });
}
