import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';

/// The card of a task in its column. It is built again only when the task or
/// the width changes, however often the board around it is.
class StillCard extends StatefulWidget {
  /// Creates the card of [task].
  const StillCard(this.task, {required this.isNarrow, super.key});

  /// What is on the card.
  final Task task;

  /// Whether the column is narrow.
  final bool isNarrow;

  @override
  State<StillCard> createState() => _StillCardState();
}

class _StillCardState extends State<StillCard> {
  late Widget _card = _draw();

  @override
  void didUpdateWidget(StillCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.task != oldWidget.task ||
        widget.isNarrow != oldWidget.isNarrow) {
      _card = _draw();
    }
  }

  @override
  Widget build(BuildContext context) => _card;

  Widget _draw() {
    // While a card moves, it is not painted again.
    return RepaintBoundary(
      child: TaskCardView(widget.task, isNarrow: widget.isNarrow),
    );
  }
}
