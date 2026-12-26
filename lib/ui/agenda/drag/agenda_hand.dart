import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/ui/agenda/agenda_dragging_provider.dart';
import 'package:terminasks/ui/agenda/drag/agenda_aim.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_scroll.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/shared/drag/drag_breaker.dart';
import 'package:terminasks/ui/shell/window_cursor_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The block that was pressed, and how many minutes after its start.
typedef _Touch = ({String id, double grab, bool isStretching});

/// What the hand of the person does with a block of the agenda: takes it, moves
/// or stretches it over the hours, and drops it or lets it go back.
class AgendaHand {
  /// Creates it over what [readGround] gives, scrolled by [controller].
  AgendaHand(
    this._ref, {
    required TickerProvider vsync,
    required this.controller,
    required this.readGround,
  }) : _drag = _ref.read(agendaDragProvider.notifier),
       _cursor = _ref.read(windowCursorProvider.notifier) {
    _scroll = AgendaDragScroll(controller, vsync: vsync, findRoom: _findRoom);
    _breaker = DragBreaker(onBreak: cancel, onHide: cancel);
    // Another week that opens ends the drag with nobody letting it go.
    _ref.listenManual(agendaDragProvider, (_, drag) {
      if (drag == null) {
        _letGo();
      }
    });
  }

  final WidgetRef _ref;
  final AgendaDragNotifier _drag;
  final WindowCursorNotifier _cursor;
  late final AgendaDragScroll _scroll;
  late final DragBreaker _breaker;

  /// Who scrolls the agenda.
  final ScrollController controller;

  /// Reads what the agenda has on screen.
  final AgendaGround Function() readGround;

  _Touch? _touched;
  Offset _pointer = Offset.zero;
  bool _isHolding = false;

  /// The [block] was pressed at [press]. Gives whether it may be dragged: there
  /// is one drag at a time, and none while the day turns.
  bool touch(
    AgendaBlock block, {
    required Offset press,
    required bool isStretching,
  }) {
    final aim = _findAim();
    if (aim == null || _isBusy) {
      return false;
    }
    _touched = (
      id: block.task.id,
      grab: aim.at(press).minute - block.span.start,
      isStretching: isStretching,
    );
    return true;
  }

  /// Takes the block that was pressed at [press], unless it is not there any
  /// more. Its task is selected, and has the focus.
  void take(Offset press) {
    final touched = _touched;
    final found = touched == null
        ? null
        : readGround().week.draggableBlock(touched.id);
    if (touched == null || found == null || !_mayTake()) {
      return;
    }
    final (:day, :block) = found;
    _pointer = press;
    _isHolding = true;
    _breaker.hearKeys();
    _cursor.hold(
      touched.isStretching
          ? SystemMouseCursors.resizeUpDown
          : SystemMouseCursors.grabbing,
    );
    _ref.read(selectedTaskProvider.notifier).select(touched.id);
    giveFocus(_ref.read(cardFocusProvider(touched.id)));
    _drag.start(
      block.task,
      from: block.span,
      day: day,
      isStretching: touched.isStretching,
    );
  }

  /// The mouse is at [pointer].
  void move(Offset pointer) {
    if (_isHolding) {
      _pointer = pointer;
      aim();
      _scroll.follow();
    }
  }

  /// What scrolls has another end, with the mouse where it was.
  void follow() => move(_pointer);

  /// Takes the block to what the mouse is over now.
  void aim() {
    final drag = _isHolding ? _ref.read(agendaDragProvider) : null;
    final grab = _touched?.grab;
    final aim = _findAim();
    if (drag != null && grab != null && aim != null) {
      final (:day, :times) = aim.targetOf(drag, _pointer, grab: grab);
      _drag.aimAt(day, times);
    }
  }

  /// Leaves the block where it is, and saves that.
  void drop() {
    if (_isHolding) {
      _letGo();
      unawaited(_drag.drop());
    }
  }

  /// Lets the block go back to where it came from.
  void cancel() {
    if (_isHolding) {
      _letGo();
      _drag.cancel();
    }
  }

  /// The agenda leaves the screen.
  void dispose() {
    _isHolding = false;
    _breaker.dispose();
    _scroll.dispose();
    // Who shows them may be leaving with the agenda.
    scheduleMicrotask(() {
      _drag.forget();
      _cursor.release();
    });
  }

  /// Whether something of the agenda is dragged, or the day turns: the week that
  /// it may open would take the block out of the hand.
  bool get _isBusy {
    return _ref.read(agendaDraggingProvider) || _ref.read(dayTurningProvider);
  }

  /// Whether nothing is over the agenda, which has the week that is open.
  bool _mayTake() {
    final layer = _ref.read(openLayerProvider);
    final shown = readGround().week.days.first.day;
    return !_isBusy &&
        (layer == null || !layer.coversWindow) &&
        _ref.read(openDayProvider).weekStart == shown;
  }

  void _letGo() {
    if (_isHolding) {
      _isHolding = false;
      _scroll.stop();
      _breaker.leaveKeys();
      _cursor.release();
    }
  }

  AgendaAim? _findAim() {
    return AgendaAim.of(
      readGround(),
      controller: controller,
      metrics: TerminalTheme.of(_ref.context).metrics,
    );
  }

  AgendaDragRoom? _findRoom() {
    final area = _findAim()?.area;
    return area == null
        ? null
        : (
            pointer: _pointer,
            area: area,
            metrics: TerminalTheme.of(_ref.context).metrics,
          );
  }
}
