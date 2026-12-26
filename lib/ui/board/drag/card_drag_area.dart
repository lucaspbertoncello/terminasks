import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/columns/board_scrolls.dart';
import 'package:terminasks/ui/board/drag/drag_hand.dart';
import 'package:terminasks/ui/shared/drag/mouse_drag_recognizer.dart';

/// Where the cards of the board are dragged.
///
/// It follows the mouse from the press on a card: the card only hands the press
/// over, since it leaves the screen when it goes to another column, and the
/// drag goes on.
class CardDragArea extends ConsumerStatefulWidget {
  /// Creates the area around the [columns], which [builder] draws.
  const CardDragArea({required this.columns, required this.builder, super.key});

  /// What the board shows, with the dragged card where it would go.
  final List<BoardColumn> columns;

  /// Draws the board, with what scrolls it.
  final Widget Function(BoardScrolls scrolls) builder;

  /// The area around [context], or null where no card is dragged.
  static CardDragAreaState? maybeOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<_AreaScope>()?.area;
  }

  @override
  ConsumerState<CardDragArea> createState() => CardDragAreaState();
}

/// Takes the presses on the cards.
class CardDragAreaState extends ConsumerState<CardDragArea>
    with SingleTickerProviderStateMixin {
  final BoardScrolls _scrolls = BoardScrolls();
  late final DragHand _hand;
  late final MouseDragRecognizer _recognizer;

  @override
  void initState() {
    super.initState();
    _hand = DragHand(
      ref,
      vsync: this,
      scrolls: _scrolls,
      readColumns: () => widget.columns,
    );
    _recognizer = MouseDragRecognizer(
      onStart: _hand.take,
      onMove: _hand.move,
      onDrop: _hand.drop,
      onCancel: _hand.cancel,
    );
  }

  @override
  void dispose() {
    _recognizer.dispose();
    _hand.dispose();
    _scrolls.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AreaScope(
      area: this,
      child: NotificationListener<ScrollUpdateNotification>(
        // Other cards are now under the mouse, which may be still.
        onNotification: (_) {
          _hand.aim();
          return false;
        },
        child: widget.builder(_scrolls),
      ),
    );
  }

  /// The card of [task] was pressed, outside of its buttons: what the mouse
  /// does next may drag it.
  void press(
    PointerDownEvent event, {
    required Task task,
    required bool isNarrow,
  }) {
    if (_hand.touch(task, isNarrow: isNarrow)) {
      _recognizer.addPointer(event);
    }
  }
}

class _AreaScope extends InheritedWidget {
  const _AreaScope({required this.area, required super.child});

  final CardDragAreaState area;

  @override
  bool updateShouldNotify(_AreaScope oldWidget) => area != oldWidget.area;
}
