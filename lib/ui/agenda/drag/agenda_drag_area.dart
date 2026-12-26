import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/ui/agenda/drag/agenda_aim.dart';
import 'package:terminasks/ui/agenda/drag/agenda_hand.dart';
import 'package:terminasks/ui/shared/drag/mouse_drag_recognizer.dart';

/// Where the blocks of the agenda are moved and stretched.
///
/// It follows the mouse from the press on a block: the block only hands the
/// press over, since another one is drawn in its place while it is dragged.
class AgendaDragArea extends ConsumerStatefulWidget {
  /// Creates the area around [child], the agenda.
  const AgendaDragArea({
    required this.ground,
    required this.controller,
    required this.child,
    super.key,
  });

  /// What the agenda has on screen.
  final AgendaGround ground;

  /// Who scrolls the agenda.
  final ScrollController controller;

  /// The agenda.
  final Widget child;

  /// The area around [context], or null where no block is dragged.
  static AgendaDragAreaState? maybeOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<_AreaScope>()?.area;
  }

  @override
  ConsumerState<AgendaDragArea> createState() => AgendaDragAreaState();
}

/// Takes the presses on the blocks.
class AgendaDragAreaState extends ConsumerState<AgendaDragArea>
    with SingleTickerProviderStateMixin {
  late final AgendaHand _hand;
  late final MouseDragRecognizer _recognizer;

  @override
  void initState() {
    super.initState();
    _hand = AgendaHand(
      ref,
      vsync: this,
      controller: widget.controller,
      readGround: () => widget.ground,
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AreaScope(
      area: this,
      child: NotificationListener<Notification>(
        // The mouse may be still, and something else be under it.
        onNotification: (notification) {
          switch (notification) {
            case ScrollUpdateNotification():
              _hand.aim();
            case ScrollMetricsNotification():
              _hand.follow();
          }
          return false;
        },
        child: widget.child,
      ),
    );
  }

  /// The [block] was pressed outside of its box, on its grip when it
  /// [isStretching]: what the mouse does next may drag it.
  void press(
    PointerDownEvent event, {
    required AgendaBlock block,
    required bool isStretching,
  }) {
    final mayDrag = _hand.touch(
      block,
      press: event.position,
      isStretching: isStretching,
    );
    if (mayDrag) {
      _recognizer.addPointer(event);
    }
  }
}

class _AreaScope extends InheritedWidget {
  const _AreaScope({required this.area, required super.child});

  final AgendaDragAreaState area;

  @override
  bool updateShouldNotify(_AreaScope oldWidget) => area != oldWidget.area;
}
