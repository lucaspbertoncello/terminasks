import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Puts the groups of the bar of the heatmap side by side, with the last one at
/// the right side.
///
/// In one line when all fit and the window is not narrow; in as many as they
/// need when not. Each group is in the middle of the height of its line. The
/// widths add up as they are, and only each place goes to a whole pixel. The
/// line under the bar is of who uses it.
class HeatmapToolsLayout extends MultiChildRenderObjectWidget {
  /// Creates the places of the groups [children], in a window that [isNarrow]
  /// or not.
  const HeatmapToolsLayout({
    required this.isNarrow,
    required super.children,
    super.key,
  });

  /// Whether the window has up to 1100 px.
  final bool isNarrow;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderTools(TerminalTheme.of(context).metrics, isNarrow: isNarrow);
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTools).update(
      TerminalTheme.of(context).metrics,
      isNarrow: isNarrow,
    );
  }
}

class _GroupData extends ContainerBoxParentData<RenderBox> {}

/// The groups of one line, each one with its exact left side.
typedef _Line = List<(RenderBox, double)>;

class _RenderTools extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _GroupData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _GroupData> {
  _RenderTools(this._metrics, {required this._isNarrow});

  // With the line under it, in one line.
  static const double _height = 40;
  static const double _side = 12;
  static const double _apart = 24;
  static const double _wrapApart = 20;
  static const double _between = 10;
  static const double _margin = 8;

  TerminalMetrics _metrics;
  bool _isNarrow;

  void update(TerminalMetrics metrics, {required bool isNarrow}) {
    if (metrics != _metrics || isNarrow != _isNarrow) {
      _metrics = metrics;
      _isNarrow = isNarrow;
      markNeedsLayout();
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _GroupData) {
      child.parentData = _GroupData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final room = BoxConstraints(maxWidth: max(0, width - 2 * _side));
    final groups = getChildrenAsList();
    for (final group in groups) {
      group.layout(room, parentUsesSize: true);
    }
    final isOneLine = !_isNarrow && _fitsInOne(groups, room.maxWidth);
    final lines = _linesOf(
      groups,
      width: width,
      apart: isOneLine ? _apart : _wrapApart,
    );
    final height = isOneLine ? _placeOneLine(lines.single) : _placeLines(lines);
    size = constraints.constrain(Size(width, height));
  }

  bool _fitsInOne(List<RenderBox> groups, double room) {
    var taken = _apart * (groups.length - 1);
    for (final group in groups) {
      taken += group.size.width;
    }
    return taken <= room + precisionErrorTolerance;
  }

  /// Each group goes to the line below when it would pass the right side.
  List<_Line> _linesOf(
    List<RenderBox> groups, {
    required double width,
    required double apart,
  }) {
    final end = width - _side;
    final lines = <_Line>[[]];
    var left = _side;
    for (final group in groups) {
      final own = group.size.width;
      if (lines.last.isNotEmpty && left + own > end + precisionErrorTolerance) {
        lines.add([]);
        left = _side;
      }
      lines.last.add((group, group == lastChild ? end - own : left));
      left += own + apart;
    }
    return lines;
  }

  /// Places the only line in the whole height, and tells that height.
  double _placeOneLine(_Line line) {
    final height = _metrics.snap(_height) - _metrics.hairline;
    _placeIn(line, top: 0, height: height);
    return height;
  }

  /// Places the lines one below the other, and tells how high they are.
  double _placeLines(List<_Line> lines) {
    final between = _metrics.snap(_between);
    var top = _metrics.snap(_margin);
    for (final line in lines) {
      var height = 0.0;
      for (final (group, _) in line) {
        height = max(height, group.size.height);
      }
      _placeIn(line, top: top, height: height);
      top += height + between;
    }
    return top - between + _metrics.snap(_margin);
  }

  void _placeIn(_Line line, {required double top, required double height}) {
    for (final (group, left) in line) {
      if (group.parentData case final _GroupData data) {
        data.offset = Offset(
          _metrics.snap(left),
          top + _metrics.snap((height - group.size.height) / 2),
        );
      }
    }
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
