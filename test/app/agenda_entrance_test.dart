import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/columns/board_columns_view.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';

import '../support/input/turn_wheel.dart';
import '../support/motion/seen_through_fades.dart';
import '../support/platform/window_visibility.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/tasks/sample_task.dart';

const Duration _time = Duration(milliseconds: 300);
const Curve _glide = Cubic(0.16, 1, 0.3, 1);

/// Where the pane is, and how much of it is seen.
({double top, double opacity}) _pose(WidgetTester tester) {
  return (
    top: tester.getRect(agendaPane).top,
    opacity: seenThroughFades(tester, agendaPane),
  );
}

Future<void> _show(WidgetTester tester, AppView view) {
  tester.container().read(viewActionsProvider).show(view);
  return tester.pump();
}

void main() {
  testWidgets('the app that opens on the agenda shows it ready', (
    tester,
  ) async {
    await pumpAgendaDay(tester);

    expect(tester.getRect(agendaPane), const Rect.fromLTWH(16, 233, 1888, 789));
    // Not even whole: an opacity costs a layer.
    expect(
      find.ancestor(of: agendaPane, matching: find.byType(FadeTransition)),
      findsNothing,
    );
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.byType(BoardColumnsView), findsNothing);
  });

  testWidgets('the agenda that takes the place of the board comes from 8 px '
      'below, in 300 ms', (tester) async {
    await pumpDay(tester, tasks: [sampleTask()]);
    expect(agendaPane, findsNothing);

    await _show(tester, AppView.agenda);
    expect(find.byType(BoardColumnsView), findsNothing);
    expect(_pose(tester), (top: 241.0, opacity: 0.0));
    // The board had read the week.
    expect(agendaBlock('t1'), findsOneWidget);

    await tester.pump(_time * 0.5);
    final half = _glide.transform(0.5);
    expect(_pose(tester).top, closeTo(241 - 8 * half, 0.001));
    expect(_pose(tester).opacity, closeTo(half, 0.001));

    await tester.pump(_time * 0.5 - const Duration(milliseconds: 10));
    expect(_pose(tester).opacity, lessThan(1));

    await tester.pump(const Duration(milliseconds: 10));
    expect(_pose(tester), (top: 233.0, opacity: 1.0));
  });

  testWidgets('it comes back in motion, and at the place where it opens', (
    tester,
  ) async {
    await pumpAgendaDay(tester, physicalSize: const Size(980, 640));
    final opening = agendaScroll(tester).pixels;
    await turnWheel(tester, agendaSight(tester).center, const Offset(0, -90));

    await _show(tester, AppView.board);
    expect(agendaPane, findsNothing);
    expect(find.byType(BoardColumnsView), findsOneWidget);
    await _show(tester, AppView.agenda);

    expect(_pose(tester).opacity, 0);
    expect(agendaScroll(tester).pixels, opening);
    await tester.pump(_time);
  });

  testWidgets('shown with the window hidden, it is in its place when the '
      'window is back', (tester) async {
    await pumpDay(tester);
    tester.container().read(viewActionsProvider).show(AppView.agenda);
    // The frame that was already asked for is drawn with the window hidden.
    hideWindow(tester);
    await tester.pump();

    showWindow(tester);
    await tester.pump();

    expect(_pose(tester), (top: 233.0, opacity: 1.0));
  });

  testWidgets('without motion it is there in the next frame', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpDay(tester);

    await _show(tester, AppView.agenda);
    await tester.pump();

    expect(_pose(tester), (top: 233.0, opacity: 1.0));
  });
}
