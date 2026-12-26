import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The parts of a [ScrollAreaLayout].
enum ScrollAreaSlot {
  /// What scrolls.
  content,

  /// The scrollbar.
  bar,
}

/// Puts a scrollbar beside its content, only when the content does not fit. Its
/// room may be there also without it.
///
/// The content is measured before anything is drawn, so that the bar appears in
/// the same frame in which it is needed. Without it, the bar has no size.
class ScrollAreaLayout
    extends SlottedMultiChildRenderObjectWidget<ScrollAreaSlot, RenderBox> {
  /// Creates the place of [content] and of its [bar].
  const ScrollAreaLayout({
    required this.axis,
    required this.content,
    required this.bar,
    this.keepsBarRoom = false,
    super.key,
  });

  /// The way in which the content goes.
  final Axis axis;

  /// What scrolls. It has to know how long it is before it is laid out.
  final Widget content;

  /// The scrollbar, which goes to the right of the content or below it.
  final Widget bar;

  /// Whether the content leaves room for the bar also when there is none.
  final bool keepsBarRoom;

  @override
  Iterable<ScrollAreaSlot> get slots => ScrollAreaSlot.values;

  @override
  Widget childForSlot(ScrollAreaSlot slot) => switch (slot) {
    ScrollAreaSlot.content => content,
    ScrollAreaSlot.bar => bar,
  };

  @override
  SlottedContainerRenderObjectMixin<ScrollAreaSlot, RenderBox>
  createRenderObject(BuildContext context) {
    return _RenderScrollAreaLayout(_rulesIn(context));
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderScrollAreaLayout).rules = _rulesIn(context);
  }

  _Rules _rulesIn(BuildContext context) => (
    axis: axis,
    metrics: TerminalTheme.of(context).metrics,
    keepsBarRoom: keepsBarRoom,
  );
}

/// What decides the places, besides the content.
typedef _Rules = ({Axis axis, TerminalMetrics metrics, bool keepsBarRoom});

class _RenderScrollAreaLayout extends RenderBox
    with SlottedContainerRenderObjectMixin<ScrollAreaSlot, RenderBox> {
  _RenderScrollAreaLayout(this._rules);

  // What the bar takes from the content.
  static const double _thickness = 11;

  _Rules _rules;

  set rules(_Rules value) {
    if (value != _rules) {
      _rules = value;
      markNeedsLayout();
    }
  }

  Axis get _axis => _rules.axis;

  /// The width of the content, and of the bar when the content is higher than
  /// [height] or the bar keeps its room.
  @override
  double computeMaxIntrinsicWidth(double height) {
    final content = childForSlot(ScrollAreaSlot.content);
    if (content == null) {
      return 0;
    }
    final width = content.getMaxIntrinsicWidth(height);
    final hasBar =
        _axis == Axis.vertical &&
        (_rules.keepsBarRoom ||
            content.getMaxIntrinsicHeight(width) >
                height + precisionErrorTolerance);
    return hasBar ? width + _rules.metrics.snap(_thickness) : width;
  }

  @override
  void performLayout() {
    final content = childForSlot(ScrollAreaSlot.content);
    final bar = childForSlot(ScrollAreaSlot.bar);
    if (content == null || bar == null) {
      size = constraints.smallest;
      return;
    }
    final (:across, :along, :overflows) = _roomFor(content);
    final taken = overflows || _rules.keepsBarRoom ? _barIn(across) : 0.0;
    content.layout(
      BoxConstraints.tight(_sizeOf(along: along, across: across - taken)),
    );
    bar.layout(
      BoxConstraints.tight(
        _sizeOf(along: overflows ? along : 0, across: taken),
      ),
    );
    if (bar.parentData case final BoxParentData data) {
      data.offset = switch (_axis) {
        Axis.vertical => Offset(across - taken, 0),
        Axis.horizontal => Offset(0, across - taken),
      };
    }
    size = _sizeOf(along: along, across: across);
  }

  /// What the bar takes from a room [across] wide.
  double _barIn(double across) => min(_rules.metrics.snap(_thickness), across);

  /// The room there is, and whether [content] is longer than it, with the whole
  /// room across for itself, or what a bar that keeps its room leaves.
  ({double across, double along, bool overflows}) _roomFor(RenderBox content) {
    final BoxConstraints(maxWidth: width, maxHeight: height) = constraints;
    final across = _axis == Axis.vertical ? width : height;
    final free = _rules.keepsBarRoom ? across - _barIn(across) : across;
    final length = switch (_axis) {
      Axis.vertical => content.getMaxIntrinsicHeight(free),
      Axis.horizontal => content.getMaxIntrinsicWidth(free),
    };
    final along = switch (_axis) {
      Axis.vertical => constraints.constrainHeight(length),
      Axis.horizontal => constraints.constrainWidth(length),
    };
    return (
      across: across,
      along: along,
      overflows: length > along + precisionErrorTolerance,
    );
  }

  Size _sizeOf({required double along, required double across}) {
    return switch (_axis) {
      Axis.vertical => Size(across, along),
      Axis.horizontal => Size(along, across),
    };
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
