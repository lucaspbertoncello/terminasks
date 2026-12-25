import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';

import '../../support/pump/pump_gate.dart';
import '../../support/pump/pump_toasts.dart';

const String _notice = 'virou o dia: 3 tarefas foram para atrasado';

void main() {
  testWidgets('hands the day and the filter to the app', (tester) async {
    // Not the day of the clock: it is the one the tasks were taken to.
    final day = Day(2026, 12, 23);
    final filter = BoardFilter.empty.toggled(FilterFacet.status, 'late');

    await pumpGate(
      tester,
      first: readyStartup(today: day, filter: filter),
    );

    expect(tester.container().read(initialTodayProvider), day);
    expect(tester.container().read(initialFilterProvider), filter);
  });

  testWidgets('hands to the app why the day was not turned', (tester) async {
    await pumpGate(
      tester,
      first: readyStartup(
        rolloverFailure: const WriteFailure(isDiskFull: true, cause: 'full'),
      ),
    );
    await tester.pump();

    expect(
      find.text('sem espaço no disco; a mudança foi desfeita'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 7));
  });

  testWidgets(
    'tells once that the day turned when trying again opens the app',
    (tester) async {
      await pumpGate(
        tester,
        first: failedStartup,
        load: () async => readyStartup(movedCount: 3),
      );
      expect(shownToasts, findsNothing);

      await tester.tap(find.text('tentar de novo'));
      await tester.pumpAndSettle();
      expect(toastOf(_notice), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(shownToasts, findsNothing);
      expect(tester.takeAnnouncements().map((said) => said.message), [_notice]);
    },
  );
}
