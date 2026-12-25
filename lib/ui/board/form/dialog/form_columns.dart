import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Three columns side by side, the first one larger than the others, each one
/// starting and ending on a whole pixel.
class FormColumns extends MultiChildRenderObjectWidget {
  /// Creates the three columns of [children].
  const FormColumns({required super.children, super.key})
    : assert(children.length == 3, 'the form has three columns');

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderFormColumns(TerminalTheme.of(context).metrics);
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderFormColumns).metrics = TerminalTheme.of(context)
        .metrics;
  }
}

class _ColumnData extends ContainerBoxParentData<RenderBox> {}

class _RenderFormColumns extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ColumnData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ColumnData> {
  _RenderFormColumns(this._metrics);

  // How much of the width each one takes, and what stays between two.
  static const List<double> _shares = [1.35, 1, 1];
  static const double _gap = 12;

  TerminalMetrics _metrics;

  set metrics(TerminalMetrics value) {
    if (value != _metrics) {
      _metrics = value;
      markNeedsLayout();
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ColumnData) {
      child.parentData = _ColumnData();
    }
  }

  /// Where each column starts and ends in [width], rounded from where the
  /// browser puts them, so that no error adds up.
  List<(double, double)> _spansIn(double width) {
    final gaps = _gap * (_shares.length - 1);
    final unit = (width - gaps) / _shares.reduce((all, share) => all + share);
    final spans = <(double, double)>[];
    var start = 0.0;
    for (final share in _shares) {
      final end = start + unit * share;
      spans.add((_metrics.snap(start), _metrics.snap(end)));
      start = end + _gap;
    }
    return spans;
  }

  @override
  double computeMinIntrinsicHeight(double width) => _heightIn(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightIn(width);

  double _heightIn(double width) {
    var (height, child) = (0.0, firstChild);
    for (final (start, end) in _spansIn(width)) {
      height = max(height, child?.getMaxIntrinsicHeight(end - start) ?? 0);
      child = child == null ? null : childAfter(child);
    }
    return height;
  }

  @override
  void performLayout() {
    var (height, child) = (0.0, firstChild);
    for (final (start, end) in _spansIn(constraints.maxWidth)) {
      if (child == null) {
        break;
      }
      child.layout(
        BoxConstraints.tightFor(width: end - start),
        parentUsesSize: true,
      );
      if (child.parentData case final _ColumnData data) {
        data.offset = Offset(start, 0);
      }
      height = max(height, child.size.height);
      child = childAfter(child);
    }
    size = constraints.constrain(Size(constraints.maxWidth, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}
