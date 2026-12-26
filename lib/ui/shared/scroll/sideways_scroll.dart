import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/scroll_by_wheel.dart';
import 'package:terminasks/ui/shared/scroll/whole_pixel_physics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Scrolls a line sideways when it does not fit in its room, with two fingers
/// or with the wheel, with or without Shift.
///
/// As in today's app it has no scrollbar, which makes it the exception to
/// `TerminalScrollArea`.
class SidewaysScroll extends StatelessWidget {
  /// Creates the scroll of [child], which [controller] moves.
  const SidewaysScroll({
    required this.controller,
    required this.padding,
    required this.child,
    this.hitTestBehavior = HitTestBehavior.opaque,
    super.key,
  });

  /// Says where the line is, and takes it elsewhere.
  final ScrollController controller;

  /// The room around [child] that scrolls with it, as for the ring of the focus.
  final EdgeInsets padding;

  /// Whether what is empty in the line takes the mouse, or leaves it to what is
  /// behind.
  final HitTestBehavior hitTestBehavior;

  /// What may be wider than the room.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    // It comes after the scroll of Flutter, which takes what already goes
    // sideways.
    return Listener(
      onPointerSignal: (event) => scrollByWheel(
        event,
        position: controller.position,
        axis: Axis.horizontal,
        metrics: metrics,
      ),
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context)
            .copyWith(scrollbars: false, overscroll: false),
        child: SingleChildScrollView(
          controller: controller,
          scrollDirection: Axis.horizontal,
          padding: padding,
          physics: WholePixelPhysics(metrics),
          hitTestBehavior: hitTestBehavior,
          child: child,
        ),
      ),
    );
  }
}
