import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/week/week_strip.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';
import 'package:terminasks/ui/window/window_button.dart';

import '../support/fakes/fake_app_window.dart';
import '../support/input/click_on.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_week.dart';

Future<void> _drag(WidgetTester tester, Offset from) async {
  await tester.dragFrom(
    from,
    const Offset(30, 0),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pump(kDoubleTapTimeout);
}

void main() {
  for (final (name, layer) in [
    ('form', const TaskFormLayer(NewTaskTarget())),
    ('help', const HelpLayer()),
    ('panel of the categories', const CategoriesLayer()),
    ('list of the fixed tasks', const RoutineListLayer()),
    ('panel of the copies', const BackupsLayer()),
  ]) {
    testWidgets('under the $name, the bar at the top only moves the window', (
      tester,
    ) async {
      final container = await pumpDay(tester);
      final window = container.read(appWindowProvider) as FakeAppWindow;
      layersOf(tester).open(layer);
      await settleLayer(tester);

      for (final part in ['day:2026-12-26', 'todayButton', 'newTaskButton']) {
        window.calls.clear();
        final at = tester.getCenter(weekPart(part));
        await tester.tapAt(at, kind: PointerDeviceKind.mouse);
        await tester.pump(kDoubleTapTimeout);
        await _drag(tester, at);
        expect(window.calls, ['startDragging'], reason: part);
      }
      expect(container.read(openDayProvider), Day(2026, 12, 24));
      expect(container.read(openLayerProvider), layer);
    }, variant: onWindows);

    testWidgets('under the $name, the buttons and the edges of the window '
        'work', (tester) async {
      final container = await pumpDay(tester);
      final window = container.read(appWindowProvider) as FakeAppWindow;
      layersOf(tester).open(layer);
      await settleLayer(tester);

      for (final button in ['minimizar', 'maximizar', 'fechar']) {
        await clickOn(tester, _windowButton(button));
      }
      // The only edge that Windows leaves to the app.
      await _drag(tester, const Offset(960, 3));

      expect(window.calls, [
        'minimize',
        'toggleMaximized',
        'close',
        'startResizing top',
      ]);
      expect(container.read(openLayerProvider), layer);
    }, variant: onWindows);
  }

  testWidgets('the bar answers again as soon as the form starts to leave', (
    tester,
  ) async {
    final container = await pumpDay(tester);
    await openNewTask(tester);

    layersOf(tester).close();
    await tester.pump();
    await clickOn(tester, weekPart('day:2026-12-26'));

    expect(container.read(openDayProvider), Day(2026, 12, 26));
    await settleLayer(tester);
  }, variant: onWindows);

  testWidgets('the bar still answers under the calendar', (tester) async {
    final container = await pumpDay(tester);
    layersOf(tester).open(const MonthCalendarLayer());
    await settleLayer(tester);

    // The calendar has the same day.
    final day = find.descendant(
      of: find.byType(WeekStrip),
      matching: weekPart('day:2026-12-26'),
    );
    await clickOn(tester, day);
    await settleLayer(tester);

    expect(container.read(openDayProvider), Day(2026, 12, 26));
    expect(container.read(openLayerProvider), isNull);
  }, variant: onWindows);

  testWidgets('nothing of the board answers behind the ground', (tester) async {
    final container = await pumpDay(tester);
    // The search field of the board, the only one before a box opens.
    final search = find.byType(EditableText);
    final field = tester.getRect(search);
    final focus = tester.widget<EditableText>(search).focusNode;

    layersOf(tester).open(const CategoriesLayer());
    await settleLayer(tester);
    // The box of the help covers the field; this one leaves it on the ground.
    final box = tester.getRect(find.byKey(const ValueKey('categories')));
    expect(box.overlaps(field), isFalse);
    await tester.tapAt(field.center, kind: PointerDeviceKind.mouse);
    await settleLayer(tester);

    expect(focus.hasFocus, isFalse);
    expect(container.read(openLayerProvider), isNull);
  }, variant: onWindows);
}

/// The button of the window named [label], which the ground hides from the
/// screen reader.
Finder _windowButton(String label) {
  return find.byWidgetPredicate(
    (widget) => widget is WindowButton && widget.label == label,
  );
}
