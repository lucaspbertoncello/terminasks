import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/agenda/agenda_heights.dart';
import 'package:terminasks/ui/agenda/drag/agenda_aim.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The block that is dragged, over the strips and all the days, which it covers
/// from the mouse. It is empty when none is.
///
/// It is as high as they are, or up to the foot of the block when it goes past
/// them.
class AgendaDragLayer extends ConsumerWidget {
  /// Creates it over [ground]. [blockBuilder] draws the block, which fills the
  /// frame that it gets.
  const AgendaDragLayer({
    required this.ground,
    required this.blockBuilder,
    super.key,
  });

  /// What the agenda has on screen, with the block where it was taken.
  final AgendaGround ground;

  /// Draws a block.
  final Widget Function(AgendaBlock block) blockBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drag = ref.watch(agendaDragProvider);
    if (drag == null) {
      return const SizedBox.shrink();
    }
    final (:week, :openDay, :size) = ground;
    final span = spanOfTimes(drag.times);
    final moving = week.moving(drag.task.id, day: drag.day, span: span);
    final scale = (firstHour: week.firstHour, hourHeight: size.hourHeight);
    final metrics = TerminalTheme.of(context).metrics;
    // It is below the header.
    final top = hoursTop(week, metrics) - headerHeight(metrics);
    return SizedBox(
      height: top + daysHeight(week, scale, metrics, inHand: span),
      child: LayoutBuilder(
        builder: (_, constraints) {
          final edges = dayEdges(
            width: constraints.maxWidth,
            weights: size.weightsFor(openDay),
            metrics: metrics,
          );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (index, day) in moving.days.indexed)
                for (final block in day.blocks)
                  if (block.isMoving)
                    Positioned.fromRect(
                      rect: blockFrame(
                        block.span,
                        block.share,
                        scale: scale,
                        dayWidth: edges[index + 1] - edges[index],
                        metrics: metrics,
                      ).translate(edges[index], top),
                      child: blockBuilder(block),
                    ),
              // What is under the mouse neither lights up nor shows its tooltip.
              const Positioned.fill(child: MouseRegion()),
            ],
          );
        },
      ),
    );
  }
}
