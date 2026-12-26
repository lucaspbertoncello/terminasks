import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';
import 'package:terminasks/ui/views/view_switcher_view.dart';

import '../../support/database/board_container.dart';
import '../../support/input/click_on.dart';
import '../../support/pump/pump_themed.dart';
import '../../support/pump/pump_until_done.dart';
import '../../support/pump/pump_view_switcher.dart';

/// Shows the switcher of the app, and gives its providers.
Future<ProviderContainer> _pump(WidgetTester tester) async {
  final container = await pumpUntilDone(tester, boardContainer);
  await pumpThemed(
    tester,
    UncontrolledProviderScope(
      container: container,
      child: const Align(
        alignment: Alignment.topLeft,
        child: ViewSwitcherView(),
      ),
    ),
  );
  return container;
}

double _markerLeft(WidgetTester tester) => tester.getRect(viewMarker).left;

double _optionLeft(WidgetTester tester, AppView view) {
  return tester.getRect(viewOption(view)).left;
}

void main() {
  testWidgets('a click on an option puts its view on screen', (tester) async {
    final container = await _pump(tester);
    expect(_markerLeft(tester), _optionLeft(tester, AppView.board));

    await clickOn(tester, viewOption(AppView.agenda));
    await tester.pumpAndSettle();

    expect(container.read(viewProvider), AppView.agenda);
    expect(_markerLeft(tester), _optionLeft(tester, AppView.agenda));
  });

  testWidgets('a click on the view that is shown changes nothing', (
    tester,
  ) async {
    final container = await _pump(tester);

    for (final view in AppView.values) {
      container.read(viewActionsProvider).show(view);
      await tester.pumpAndSettle();

      await clickOn(tester, viewOption(view));
      await tester.pumpAndSettle();

      expect(container.read(viewProvider), view);
      expect(_markerLeft(tester), _optionLeft(tester, view));
    }
  });

  testWidgets('it marks the view that is changed from elsewhere', (
    tester,
  ) async {
    final container = await _pump(tester);

    container.read(viewActionsProvider).show(AppView.agenda);
    await tester.pumpAndSettle();

    expect(_markerLeft(tester), _optionLeft(tester, AppView.agenda));
  });
}
