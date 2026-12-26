import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/agenda/agenda_pane.dart';

import '../look/agenda_state.dart';
import '../look/pump_look.dart';
import '../look/today_look.dart';
import 'agenda_items.dart';

/// What the agenda of [pumpAgenda] asked for, in order: `open 2026-12-25`,
/// `restore`, `touched`, `hold resizeUpDown`, `hours 46.0`,
/// `days 232 292 171 ...` or `let go, changed`.
typedef AgendaCalls = List<String>;

/// Shows the pane of [state] in its place in the window, with a plain box of the
/// color of today where each block and each chip goes, or with [items] in their
/// place.
///
/// [week], [now], [scroll] and [hasFailed] change what the state has. The
/// controller of the scrolling is given back.
Future<ScrollController> pumpAgenda(
  WidgetTester tester,
  AgendaState state, {
  Tone tone = Tone.dark,
  AgendaWeek? week,
  DateTime? now,
  double? scroll,
  bool hasFailed = false,
  AgendaCalls? calls,
  AgendaItems? items,
}) async {
  final controller = ScrollController(
    initialScrollOffset: scroll ?? state.scroll,
  );
  addTearDown(controller.dispose);
  await pumpLook(
    tester,
    state.look,
    agendaPaneOf(
      state,
      controller: controller,
      tone: tone,
      week: week,
      now: now,
      hasFailed: hasFailed,
      calls: calls,
      items: items,
    ),
    at: _placeOf(state),
    tone: tone,
    fills: true,
  );
  return controller;
}

// A state measured only under the mouse does not say where the pane is: it is
// where it is in the same window.
Rect _placeOf(AgendaState state) {
  final look =
      state.look.parts['agenda'] ?? agendaState('agenda').look.parts['agenda'];
  return look!.rect;
}

/// The pane of [pumpAgenda], to be shown in any other way.
AgendaPane agendaPaneOf(
  AgendaState state, {
  required ScrollController controller,
  Tone tone = Tone.dark,
  AgendaWeek? week,
  DateTime? now,
  bool hasFailed = false,
  AgendaCalls? calls,
  AgendaItems? items,
}) {
  final moment = now ?? state.scene.now;
  return AgendaPane(
    week: week ?? agendaWeekOf(state),
    openDay: state.openDay,
    today: Day.of(moment),
    now: moment,
    size: state.size,
    hasFailed: hasFailed,
    controller: controller,
    onTouched: () => calls?.add('touched'),
    onOpenDay: (day) => calls?.add('open ${day.code}'),
    onRestore: () => calls?.add('restore'),
    onHourHeight: (height) => calls?.add('hours $height'),
    onDayWidths: (widths) =>
        calls?.add('days ${widths.map((width) => width.round()).join(' ')}'),
    onResizeStart: (cursor) {
      calls?.add('hold ${(cursor as SystemMouseCursor).kind}');
      return true;
    },
    onResizeEnd: ({required hasChanged}) =>
        calls?.add(hasChanged ? 'let go, changed' : 'let go, the same'),
    blockBuilder: items?.block ?? (block) => _blockBox(state.look, block, tone),
    chipBuilder:
        items?.chip ??
        (chip, {required isLate}) =>
            _chipBox(state.look, chip, tone, isLate: isLate),
  );
}

Widget _blockBox(TodayLook look, AgendaBlock block, Tone tone) {
  final name = 'block:${block.task.id}';
  return ColoredBox(key: ValueKey(name), color: _ground(look, name, tone));
}

Widget _chipBox(
  TodayLook look,
  AgendaChip chip,
  Tone tone, {
  required bool isLate,
}) {
  final name = 'chip:${chip.task.id}';
  final strip = isLate ? 'late' : 'anyTime';
  return ColoredBox(
    key: ValueKey(name),
    color: _ground(look, '$strip/$name', tone),
  );
}

// Nothing where today's app was not measured.
Color _ground(TodayLook look, String path, Tone tone) {
  final probe = look.parts[path]?.probes
      .where((probe) => probe.side == 'ground')
      .firstOrNull;
  final color = tone == Tone.dark ? probe?.dark : probe?.light;
  return color ?? const Color(0x00000000);
}
