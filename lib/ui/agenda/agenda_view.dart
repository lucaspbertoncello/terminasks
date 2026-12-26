import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/agenda_acts.dart';
import 'package:terminasks/ui/agenda/agenda_arrival.dart';
import 'package:terminasks/ui/agenda/agenda_entrance.dart';
import 'package:terminasks/ui/agenda/agenda_focus.dart';
import 'package:terminasks/ui/agenda/agenda_pane.dart';
import 'package:terminasks/ui/agenda/agenda_pops.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/agenda/agenda_reach.dart';
import 'package:terminasks/ui/agenda/agenda_room.dart';
import 'package:terminasks/ui/agenda/agenda_scroll_place.dart';
import 'package:terminasks/ui/agenda/agenda_shown.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_area.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_layer.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/agenda/item/agenda_item_view.dart';
import 'package:terminasks/ui/agenda/item/agenda_spot.dart';
import 'package:terminasks/ui/agenda/resize/agenda_resize_hand.dart';
import 'package:terminasks/ui/agenda/resize/agenda_resize_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/clock/now_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The agenda of the open week, with what the person does in it.
///
/// While another week does not arrive from the database, it goes on showing the
/// one that was there, and nothing in it answers.
class AgendaView extends ConsumerStatefulWidget {
  /// Creates the agenda, which fills its room.
  const AgendaView({required this.entersInMotion, super.key});

  /// Whether it comes up to its place, and is not there at once.
  final bool entersInMotion;

  @override
  ConsumerState<AgendaView> createState() => _AgendaViewState();
}

class _AgendaViewState extends ConsumerState<AgendaView> {
  late AgendaShown _shown;
  late final AgendaReach _reach;
  late final AgendaScrollPlace _place = AgendaScrollPlace(_scene);
  late final AgendaPops _pops = AgendaPops(onEnd: () => setState(() {}));

  late final AgendaActs _acts = AgendaActs(ref, isWaiting: () => _isWaiting);

  late final AgendaResizeHand _resize;

  late final AgendaFocus _focus = AgendaFocus(
    nodeOf: (id) => ref.read(cardFocusProvider(id)),
  );

  /// Whether another week was opened, and is still to come.
  bool get _isWaiting => !_isOfShownWeek(ref.read(openDayProvider));

  AgendaScene get _scene => (
    week: _shown.week,
    size: ref.read(agendaSizeProvider),
    today: _shown.today,
    now: ref.read(nowProvider),
    metrics: TerminalTheme.of(context).metrics,
  );

  @override
  void initState() {
    super.initState();
    _shown = arrivedAgenda(ref) ?? emptyAgenda(ref, hasFailed: false);
    _resize = AgendaResizeHand(ref);
    _reach = AgendaReach(onArrive: _hold, onReach: _acts.select);
    ref
      ..listenManual(agendaProvider, (_, _) => _receive())
      ..listenManual(agendaDragProvider, (_, drag) {
        // What arrived meanwhile, with the block where it was dropped.
        if (drag == null) {
          _receive();
        }
      })
      ..listenManual(openDayProvider, (_, day) {
        // Another week is told by the agenda, once it comes. After a failure it
        // may have nothing new to tell: the same failure is not told again.
        if (_isOfShownWeek(day) || _shown.hasFailed) {
          _receive();
        }
      })
      ..listenManual(agendaSizeProvider, (_, _) {
        // By the keys, by the mouse or by the button.
        _place
          ..hold()
          ..follow(_scene);
      })
      ..listenManual(nowProvider, (_, _) => _place.follow(_scene));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The measures of the screen are not there before, and also change later.
    _place.follow(_scene);
  }

  @override
  void dispose() {
    _reach.dispose();
    _pops.clear();
    _focus.clear();
    _place.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (:week, :openDay, :today, :hasFailed) = _shown;
    final size = ref.watch(agendaSizeProvider);
    final ground = (week: week, openDay: openDay, size: size);
    Widget blockOf(AgendaBlock block) => _itemIn(HoursSpot(block));
    final agenda = AgendaRoom(
      child: AgendaDragArea(
        ground: ground,
        controller: _place.controller,
        child: AgendaPane(
          week: week,
          openDay: openDay,
          today: today,
          now: ref.watch(nowProvider),
          size: size,
          hasFailed: hasFailed,
          controller: _place.controller,
          onTouched: _place.hold,
          onOpenDay: _acts.openDay,
          onRestore: _acts.restoreSize,
          isSizing: ref.watch(agendaResizeProvider),
          onHourHeight: _resize.dragHours,
          onDayWidths: _resize.dragDays,
          onResizeStart: _resize.take,
          onResizeEnd: _resize.letGo,
          blockBuilder: blockOf,
          chipBuilder: (chip, {required isLate}) =>
              _itemIn(StripSpot(chip, isLate: isLate)),
          overDays: AgendaDragLayer(ground: ground, blockBuilder: blockOf),
        ),
      ),
    );
    return widget.entersInMotion ? AgendaEntrance(child: agenda) : agenda;
  }

  Widget _itemIn(AgendaSpot spot) {
    final id = spot.task.id;
    return AgendaItemView(
      spot,
      // A late one may have a plate in the hours and a chip in the strip.
      hasFocusOfTask: spot is HoursSpot || _shown.week.blockOf(id) == null,
      // One that is open again may be born in another place before its pop ends.
      isPopping: spot.task.status == TaskStatus.done && _pops.has(id),
      onToggle: () => _acts.toggle(id),
      onOpen: () => _acts.open(id),
    );
  }

  bool _isOfShownWeek(Day day) => day.weekStart == _shown.openDay.weekStart;

  /// Puts on screen what arrived, with the focus and the scroll in their places
  /// before it is drawn. While a block is dragged, it waits for the end.
  void _receive() {
    final isDragging = ref.read(agendaDragProvider) != null;
    final arrived = isDragging ? null : arrivedAgenda(ref);
    if (arrived == null) {
      return;
    }
    final before = _shown.week;
    if (!_isOfShownWeek(arrived.openDay)) {
      _pops.clear();
    }
    _pops.start(
      completedIn(arrived.week, before: before),
      time: TerminalTheme.of(context).motion.checkPop,
    );
    _focus.follow(
      _shown,
      arrived,
      frame: FocusScope.of(context, createDependency: false),
    );
    setState(() => _shown = arrived);
    _place.follow(_scene);
  }

  // Not the one of the place itself, which needs the measures of the screen to
  // be created.
  void _hold() => _place.hold();
}
