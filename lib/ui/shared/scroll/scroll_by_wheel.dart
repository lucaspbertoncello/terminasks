import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/whole_pixel_physics.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Scrolls [position], which goes along [axis], by what the wheel of [event]
/// asks, up to a whole physical pixel.
///
/// A wheel only goes down, and it also moves what goes sideways. With Shift it
/// leaves what goes down where it is. An event that does not move [position] is
/// left to what is around.
void scrollByWheel(
  PointerSignalEvent event, {
  required ScrollPosition position,
  required Axis axis,
  required TerminalMetrics metrics,
}) {
  if (event is! PointerScrollEvent) {
    return;
  }
  final Offset(:dx, :dy) = event.scrollDelta;
  final along = switch (axis) {
    Axis.horizontal => dx != 0 ? dx : dy,
    Axis.vertical => HardwareKeyboard.instance.isShiftPressed ? dx : dy,
  };
  final target = wholeScroll(position, position.pixels + along, metrics);
  if (target != position.pixels) {
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => position.pointerScroll(target - position.pixels),
    );
  }
}
