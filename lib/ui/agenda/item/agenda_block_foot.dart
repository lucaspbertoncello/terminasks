import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/item/agenda_grip.dart';
import 'package:terminasks/ui/agenda/item/agenda_time_tag.dart';
import 'package:terminasks/ui/shared/fuse/fuse_bar.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What a block has at its foot: the hours while it is moved, the grip and the
/// fuse. It covers the whole block.
class AgendaBlockFoot extends StatelessWidget {
  /// Creates the foot of [block].
  const AgendaBlockFoot({
    required this.block,
    required this.now,
    required this.ink,
    required this.isHovered,
    super.key,
  });

  // From the sides of the block to the fuse, clear of the round corners, and
  // from the corner of the block to the hours.
  static const double _fuseInset = 7;
  static const Offset _timeInset = Offset(6, 4);

  /// The block.
  final AgendaBlock block;

  /// The moment that tells how much is left of the fuse.
  final DateTime now;

  /// The color of the block.
  final Color ink;

  /// Whether the mouse is over the block.
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return Stack(
      children: [
        if (block.isMoving)
          Positioned(
            right: metrics.snap(_timeInset.dx),
            bottom: metrics.snap(_timeInset.dy),
            child: AgendaTimeTag(key: const ValueKey('time'), span: block.span),
          ),
        if (block.task.status != TaskStatus.done)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: metrics.snap(AgendaGrip.height),
            child: AgendaGrip(
              key: const ValueKey('grip'),
              ink: ink,
              isShown: isHovered || block.isMoving,
            ),
          ),
        if (Fuse.of(block.task, now: now) case final fuse?)
          Positioned(
            left: metrics.snap(_fuseInset),
            right: metrics.snap(_fuseInset),
            bottom: 0,
            // What burns does not take the mouse from the grip under it.
            child: IgnorePointer(child: FuseBar(fuse: fuse)),
          ),
      ],
    );
  }
}
