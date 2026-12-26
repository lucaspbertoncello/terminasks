import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';

import '../input/turn_wheel.dart';
import 'pump_agenda_day.dart';

/// How far down the window the middle of what scrolls is, header included.
double agendaMiddle(WidgetTester tester) {
  final sight = agendaSight(tester);
  return (sight.top - agendaHeader + sight.bottom) / 2;
}

/// How far down the window [hours] is, as 15.25 for 15:15.
double heightOfHour(WidgetTester tester, double hours) {
  final size = tester.container().read(agendaSizeProvider);
  final end = tester.getRect(find.byKey(const ValueKey('hours'))).bottom;
  return end - (Duration.hoursPerDay - hours) * size.hourHeight;
}

/// Scrolls the agenda until [hours], as 15.25 for 15:15, is in its middle.
Future<void> bringToMiddle(WidgetTester tester, double hours) async {
  final by = heightOfHour(tester, hours) - agendaMiddle(tester);
  await turnWheel(tester, agendaSight(tester).center, Offset(0, by));
  expect(heightOfHour(tester, hours), closeTo(agendaMiddle(tester), 0.01));
}
