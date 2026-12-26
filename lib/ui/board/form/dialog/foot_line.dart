import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The parts of a [FootLine].
enum FootSlot {
  /// What is at the left.
  start,

  /// What is at the right.
  end,
}

/// Puts [start] at the left and [end] at the right, each one as wide as it is.
/// When they do not fit side by side, [end] goes to a line below, still at the
/// right.
class FootLine
    extends SlottedMultiChildRenderObjectWidget<FootSlot, RenderBox> {
  /// Creates the line. What is null takes no room.
  const FootLine({required this.start, required this.end, super.key});

  /// The least between the two, side by side or one below the other.
  static const double gap = 8;

  /// What is at the left.
  final Widget? start;

  /// What is at the right.
  final Widget? end;

  @override
  Iterable<FootSlot> get slots => FootSlot.values;

  @override
  Widget? childForSlot(FootSlot slot) => switch (slot) {
    FootSlot.start => start,
    FootSlot.end => end,
  };

  @override
  SlottedContainerRenderObjectMixin<FootSlot, RenderBox> createRenderObject(
    BuildContext context,
  ) {
    return _RenderFootLine(TerminalTheme.of(context).metrics);
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderFootLine).metrics = TerminalTheme.of(context)
        .metrics;
  }
}

class _RenderFootLine extends RenderBox
    with SlottedContainerRenderObjectMixin<FootSlot, RenderBox> {
  _RenderFootLine(this._metrics);

  TerminalMetrics _metrics;

  set metrics(TerminalMetrics metrics) {
    if (metrics != _metrics) {
      _metrics = metrics;
      markNeedsLayout();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final start = _layOut(FootSlot.start, width);
    final end = _layOut(FootSlot.end, width);
    final gap = start.isEmpty || end.isEmpty
        ? 0.0
        : _metrics.snap(FootLine.gap);
    final isOneLine =
        start.width + gap + end.width <= width + precisionErrorTolerance;
    final height = isOneLine
        ? max(start.height, end.height)
        : start.height + gap + end.height;
    size = constraints.constrain(Size(width, height));
    _place(
      FootSlot.start,
      Offset(0, isOneLine ? _metrics.snap((height - start.height) / 2) : 0),
    );
    _place(
      FootSlot.end,
      Offset(
        width - end.width,
        isOneLine
            ? _metrics.snap((height - end.height) / 2)
            : height - end.height,
      ),
    );
  }

  Size _layOut(FootSlot slot, double width) {
    final child = childForSlot(slot)
      ?..layout(BoxConstraints(maxWidth: width), parentUsesSize: true);
    return child?.size ?? Size.zero;
  }

  void _place(FootSlot slot, Offset offset) {
    if (childForSlot(slot)?.parentData case final BoxParentData data) {
      data.offset = offset;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(child, offset + _placeOf(child));
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return children.any(
      (child) => result.addWithPaintOffset(
        offset: _placeOf(child),
        position: position,
        hitTest: (result, position) =>
            child.hitTest(result, position: position),
      ),
    );
  }

  Offset _placeOf(RenderBox child) {
    return switch (child.parentData) {
      BoxParentData(:final offset) => offset,
      _ => Offset.zero,
    };
  }
}
