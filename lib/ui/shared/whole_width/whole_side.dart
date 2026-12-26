import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// As big as its child, but in whole physical pixels along [axis]. In a room
/// that is too short, it takes the ones that fit.
///
/// The child is measured and drawn as it is.
abstract class WholeSide extends SingleChildRenderObjectWidget {
  /// Creates a box around [child].
  const WholeSide({required this.axis, required Widget super.child, super.key});

  /// The side in whole pixels: the width or the height.
  final Axis axis;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderWholeSide(axis, TerminalTheme.of(context).metrics);
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final metrics = TerminalTheme.of(context).metrics;
    (renderObject as _RenderWholeSide).metrics = metrics;
  }
}

class _RenderWholeSide extends RenderProxyBox {
  _RenderWholeSide(this._axis, this._metrics);

  // Each kind of box has its own, which never changes.
  final Axis _axis;

  TerminalMetrics _metrics;

  set metrics(TerminalMetrics value) {
    if (value == _metrics) {
      return;
    }
    _metrics = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    return _along(Axis.horizontal, super.computeMinIntrinsicWidth(height));
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return _along(Axis.horizontal, super.computeMaxIntrinsicWidth(height));
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    return _along(Axis.vertical, super.computeMinIntrinsicHeight(width));
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    return _along(Axis.vertical, super.computeMaxIntrinsicHeight(width));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    return _around(super.computeDryLayout(_forChild(constraints)), constraints);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = computeSizeForNoChild(constraints);
      return;
    }
    child.layout(_forChild(constraints), parentUsesSize: true);
    size = _around(child.size, constraints);
  }

  double _along(Axis axis, double extent) {
    return axis == _axis ? _metrics.snap(extent) : extent;
  }

  /// Gives back to the child what the rounding took: a parent that is as wide
  /// as this box said would cut the end of a text by a fraction of a pixel.
  BoxConstraints _forChild(BoxConstraints constraints) {
    // The rounding takes at most half a physical pixel, and a hairline is never
    // less than a whole one.
    final taken = _metrics.hairline / 2;
    return switch (_axis) {
      Axis.horizontal => constraints.copyWith(
        maxWidth: constraints.maxWidth + taken,
      ),
      Axis.vertical => constraints.copyWith(
        maxHeight: constraints.maxHeight + taken,
      ),
    };
  }

  Size _around(Size child, BoxConstraints constraints) {
    return constraints.constrain(switch (_axis) {
      Axis.horizontal => Size(
        _within(child.width, constraints.maxWidth),
        child.height,
      ),
      Axis.vertical => Size(
        child.width,
        _within(child.height, constraints.maxHeight),
      ),
    });
  }

  double _within(double extent, double room) {
    return min(_metrics.snap(extent), _metrics.wholeWithin(room));
  }
}
