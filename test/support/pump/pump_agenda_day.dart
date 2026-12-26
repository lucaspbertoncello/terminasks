import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../sound/play_nothing.dart';
import 'pump_day.dart';

/// The pane of the agenda.
final Finder agendaPane = find.byKey(const ValueKey('agenda'));

final Finder _hours = find.byKey(const ValueKey('hours'));

/// The header of the agenda with its line, which is over what scrolls.
const double agendaHeader = 41;

/// The whole app on the agenda, as [pumpDay] shows it on the board, with
/// [openDay] open, or today without it.
Future<ProviderContainer> pumpAgendaDay(
  WidgetTester tester, {
  List<Task> tasks = const [],
  Day? openDay,
  DateTime Function()? readNow,
  AppFont font = AppFont.geist,
  Size physicalSize = const Size(1920, 1080),
  SoundPlayer playSound = playNothing,
  List<Override> overrides = const [],
}) async {
  final container = await pumpDay(
    tester,
    tasks: tasks,
    readNow: readNow,
    font: font,
    physicalSize: physicalSize,
    playSound: playSound,
    overrides: [
      initialViewProvider.overrideWithValue(AppView.agenda),
      ...overrides,
    ],
  );
  if (openDay != null) {
    await openInAgenda(tester, openDay);
  }
  return container;
}

/// Opens [day], as the keys and the week do, and waits for the database.
Future<void> openInAgenda(WidgetTester tester, Day day) async {
  tester.container().read(openDayProvider.notifier).open(day);
  await waitForDatabase(tester);
}

/// The block or the plate in the hours of the task [id], or its [part].
Finder agendaBlock(String id, [String? part]) => _itemOf('block:$id', part);

/// The chip or the plate in a strip of the task [id], or its [part].
Finder agendaChip(String id, [String? part]) => _itemOf('chip:$id', part);

Finder _itemOf(String name, String? part) {
  final item = find.descendant(
    of: agendaPane,
    matching: find.byKey(ValueKey(name)),
  );
  return part == null
      ? item
      : find.descendant(of: item, matching: find.byKey(ValueKey(part)));
}

/// The header of [day] in the agenda.
Finder agendaDay(Day day) => find.byKey(ValueKey('header:${day.code}'));

/// The name of the full [hour] at the left of the days.
Finder agendaHour(int hour) {
  return find.descendant(
    of: _hours,
    matching: find.text('${'$hour'.padLeft(2, '0')}:00'),
  );
}

/// How far down the window the name of 14:00 is.
double twoOClock(WidgetTester tester) => tester.getRect(agendaHour(14)).top;

/// What scrolls in the agenda.
ScrollPosition agendaScroll(WidgetTester tester) {
  return Scrollable.of(tester.element(find.byKey(const ValueKey('hours'))))
      .position;
}

/// What the person sees of what scrolls, below the header.
Rect agendaSight(WidgetTester tester) {
  final area = Scrollable.of(tester.element(_hours)).context.findRenderObject();
  final box = area! as RenderBox;
  final seen = box.localToGlobal(Offset.zero) & box.size;
  return Rect.fromLTRB(
    seen.left,
    seen.top + agendaHeader,
    seen.right,
    seen.bottom,
  );
}

// The room of the ring of an item, above and below it.
const double _ring = 2;

/// Expects [item] and its ring to be whole in sight, below the header.
void expectWholeInSight(WidgetTester tester, Finder item) {
  final sight = agendaSight(tester);
  final rect = tester.getRect(item);
  expect(rect.top, greaterThanOrEqualTo(sight.top + _ring));
  expect(rect.bottom, lessThanOrEqualTo(sight.bottom - _ring));
}
