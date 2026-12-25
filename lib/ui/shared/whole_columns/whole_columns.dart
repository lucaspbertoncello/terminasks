import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Columns side by side that share the whole width, each one starting and
/// ending on a whole pixel. They ask for no width of their own, and all have
/// the height that is asked of them, when one is.
class WholeColumns extends MultiChildRenderObjectWidget {
  /// Creates one column for each of [shares], with [children] in them.
  const WholeColumns({
    required this.shares,
    required this.gap,
    required super.children,
    super.key,
  }) : assert(children.length == shares.length, 'one child for each column');

  /// How much of the width each column takes, beside the others.
  final List<double> shares;

  /// What stays between two columns.
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderWholeColumns(
      TerminalTheme.of(context).metrics,
      shares: shares,
      gap: gap,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderWholeColumns).update(
      TerminalTheme.of(context).metrics,
      shares: shares,
      gap: gap,
    );
  }
}

class _ColumnData extends ContainerBoxParentData<RenderBox> {}

class _RenderWholeColumns extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ColumnData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ColumnData> {
  _RenderWholeColumns(
    this._metrics, {
    required this._shares,
    required this._gap,
  });

  TerminalMetrics _metrics;
  List<double> _shares;
  double _gap;

  void update(
    TerminalMetrics metrics, {
    required List<double> shares,
    required double gap,
  }) {
    if (metrics != _metrics || shares != _shares || gap != _gap) {
      _metrics = metrics;
      _shares = shares;
      _gap = gap;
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
    // A popover asks before it knows its width.
    final spans = width.isFinite
        ? _spansIn(width)
        : [for (final _ in _shares) (0.0, width)];
    var (height, child) = (0.0, firstChild);
    for (final (start, end) in spans) {
      height = max(height, child?.getMaxIntrinsicHeight(end - start) ?? 0);
      child = child == null ? null : childAfter(child);
    }
    return height;
  }

  @override
  void performLayout() {
    var (height, child) = (0.0, firstChild);
    final asked = constraints.hasTightHeight ? constraints.maxHeight : null;
    for (final (start, end) in _spansIn(constraints.maxWidth)) {
      if (child == null) {
        break;
      }
      child.layout(
        BoxConstraints.tightFor(width: end - start, height: asked),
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
