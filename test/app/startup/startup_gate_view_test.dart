import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_agenda_day.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_gate.dart';

void main() {
  testWidgets('opens the app on the saved view and in the saved size of the '
      'agenda, with no message and no movement', (tester) async {
    final tall = AgendaSize.standard.withHourHeight(60);

    await pumpGate(
      tester,
      first: readyStartup(view: AppView.agenda, agendaSize: tall),
    );

    final container = tester.container();
    expect(container.read(viewProvider), AppView.agenda);
    expect(container.read(agendaSizeProvider), tall);
    expect(agendaPane, findsOneWidget);
    // What comes in is seen through one.
    expect(
      find.ancestor(of: agendaPane, matching: find.byType(Opacity)),
      findsNothing,
    );
    await waitForDatabase(tester);
    expect(container.read(statusMessageProvider), isNull);
  }, variant: onWindows);
}
