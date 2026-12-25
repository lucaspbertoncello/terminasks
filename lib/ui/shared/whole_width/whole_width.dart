import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// As wide as its child in whole physical pixels, so that what comes after it
/// starts on one. In a room that is too short, it takes the ones that fit.
///
/// The child is measured and drawn as it is: no count of its letters would tell
/// how wide an emoji is.
class WholeWidth extends SingleChildRenderObjectWidget {
  /// Creates a box around [child].
  const WholeWidth({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderWholeWidth(TerminalTheme.of(context).metrics);
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final metrics = TerminalTheme.of(context).metrics;
    (renderObject as _RenderWholeWidth).metrics = metrics;
  }
}

class _RenderWholeWidth extends RenderProxyBox {
  _RenderWholeWidth(this._metrics);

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
    return _metrics.snap(super.computeMinIntrinsicWidth(height));
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return _metrics.snap(super.computeMaxIntrinsicWidth(height));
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

  /// Gives back to the child what the rounding took: a parent that is as wide
  /// as this box said would cut the end of a text by a fraction of a pixel.
  BoxConstraints _forChild(BoxConstraints constraints) {
    // The rounding takes at most half a physical pixel, and a hairline is never
    // less than a whole one.
    final taken = _metrics.hairline / 2;
    return constraints.copyWith(maxWidth: constraints.maxWidth + taken);
  }

  Size _around(Size child, BoxConstraints constraints) {
    final width = min(
      _metrics.snap(child.width),
      _wholeWithin(constraints.maxWidth),
    );
    return constraints.constrain(Size(width, child.height));
  }

  /// The most whole physical pixels that fit in [room].
  double _wholeWithin(double room) {
    if (room.isInfinite) {
      return room;
    }
    final nearest = _metrics.snap(room);
    // A room of whole pixels may come a hair short of them.
    if (nearest <= room + precisionErrorTolerance) {
      return nearest;
    }
    // It rounds down, but never to nothing.
    final under = _metrics.stroke(room);
    return under <= room ? under : 0;
  }
}
