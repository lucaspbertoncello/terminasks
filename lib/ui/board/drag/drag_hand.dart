import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/columns/board_scrolls.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/day/day_turn_provider.dart';
import 'package:terminasks/ui/board/drag/card_drag.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/drag/card_drop.dart';
import 'package:terminasks/ui/board/drag/drag_aim.dart';
import 'package:terminasks/ui/board/drag/drag_scroll.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/shared/drag/drag_breaker.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/shell/dragging_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What the hand of the person does with a card: takes it, moves it over the
/// columns, and drops it or lets it go back.
class DragHand {
  /// Creates it over the board of [_ref], whose columns are the ones that
  /// [readColumns] gives, scrolled by [scrolls].
  DragHand(
    this._ref, {
    required TickerProvider vsync,
    required BoardScrolls scrolls,
    required this.readColumns,
  }) : _drag = _ref.read(cardDragProvider.notifier) {
    _scroll = DragScroll(scrolls, vsync: vsync, findRoom: _findRoom);
    _breaker = DragBreaker(onBreak: cancel, onHide: _drag.end);
  }

  final WidgetRef _ref;
  final CardDragNotifier _drag;
  late final DragScroll _scroll;
  late final DragBreaker _breaker;

  /// Reads what the board shows, with the dragged card where it would go.
  final List<BoardColumn> Function() readColumns;

  // The last card that was pressed.
  ({String id, bool isNarrow})? _touched;

  /// The card of [task] was pressed. Gives whether it may be dragged: there is
  /// one at a time, and none while the day turns.
  bool touch(Task task, {required bool isNarrow}) {
    if (_ref.read(draggingProvider) || _ref.read(dayTurnProvider)) {
      return false;
    }
    _touched = (id: task.id, isNarrow: isNarrow);
    return true;
  }

  /// Takes the card that was pressed at [press].
  void take(Offset press) {
    final touched = _touched;
    final aim = _findAim();
    if (touched == null || aim == null || !_mayTake(touched.id)) {
      return;
    }
    final from = aim.places.shownOf(placeOfCard(touched.id));
    final card = aim.cardOf(touched.id);
    if (from == null || card == null) {
      return;
    }
    _breaker.hearKeys();
    _drag.start(
      card.task,
      from: from,
      pointer: press,
      isNarrow: touched.isNarrow,
      place: card.place,
    );
  }

  /// The mouse is at [pointer].
  void move(Offset pointer) {
    if (_held != null) {
      _drag.moveTo(pointer);
      aim();
      _scroll.follow();
    }
  }

  /// Takes the card to what the mouse is over now.
  void aim() {
    final held = _held;
    final target = held == null
        ? null
        : _findAim()?.targetOf(held, _drag.pointer.value);
    if (target != null) {
      _drag.aimAt(target.column, target.place);
    }
  }

  /// Lets the card go where it is, and saves that.
  void drop() {
    final held = _held;
    if (held == null) {
      return;
    }
    if (_drag.isAtOrigin()) {
      cancel();
      return;
    }
    _drag.drop();
    unawaited(CardDrop(_ref).save(held, readColumns()));
    _letGo();
  }

  /// Lets the card go back to where it came from.
  void cancel() {
    if (_held != null) {
      _drag.cancel();
      _letGo();
    }
  }

  /// The board leaves the screen.
  void dispose() {
    _breaker.dispose();
    _scroll.dispose();
    // Who shows the drag may be leaving with the board.
    scheduleMicrotask(_drag.forget);
  }

  /// The drag while the card is in the hand.
  CardDrag? get _held {
    final drag = _ref.read(cardDragProvider);
    return drag == null || drag.isFalling ? null : drag;
  }

  /// Whether the card of the task [id] may be taken: the form is not open, the
  /// day did not begin to turn since the press, and the card is not on its way
  /// out, alone or with its day.
  bool _mayTake(String id) {
    final columns = _ref.read(boardPictureProvider).columns;
    return _ref.read(openLayerProvider) is! TaskFormLayer &&
        !_ref.read(dayTurnProvider) &&
        placedCards(columns).any((card) => card.id == id);
  }

  void _letGo() {
    _scroll.stop();
    _breaker.leaveKeys();
    if (TerminalTheme.of(_ref.context).motion.isReduced) {
      _drag.end();
    }
  }

  DragAim? _findAim() {
    final places = MotionPlaces.maybeOf(_ref.context);
    return places == null
        ? null
        : DragAim(
            columns: readColumns(),
            places: places,
            metrics: TerminalTheme.of(_ref.context).metrics,
          );
  }

  DragRoom? _findRoom() {
    final board = _ref.context.findRenderObject();
    final aim = _findAim();
    if (aim == null || board is! RenderBox) {
      return null;
    }
    final pointer = _drag.pointer.value;
    final column = aim.columnAt(pointer);
    return (
      pointer: pointer,
      board: board.localToGlobal(Offset.zero) & board.size,
      column: column,
      list: column == null ? null : aim.places.slotOf(placeOfList(column)),
      metrics: aim.metrics,
    );
  }
}
