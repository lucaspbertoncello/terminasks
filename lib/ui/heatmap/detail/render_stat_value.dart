import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

class _PlaceData extends ContainerBoxParentData<RenderBox> {}

/// Puts the value of a number and its small text, and knows how high the two
/// are in a width, before anything is laid out.
class RenderStatValue extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PlaceData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PlaceData> {
  /// Creates the place of the value, which is the first child, and of the
  /// small text, when there is a second one.
  RenderStatValue(
    this._metrics, {
    required this._emptyColumns,
    required this._columnGap,
    required this._besideGap,
  });

  // From the value to the small text beside it.
  static const double _noteGap = 8;

  // What the small text leaves before what is at the right.
  static const double _clearance = 8;

  // The value and the small text stand on one row of letters, in different
  // sizes: together they are higher than the line of either.
  static const double _besideHeight = 26;

  TerminalMetrics _metrics;
  int _emptyColumns;
  double _columnGap;
  double _besideGap;

  /// Takes what may have changed.
  void update(
    TerminalMetrics metrics, {
    required int emptyColumns,
    required double columnGap,
    required double besideGap,
  }) {
    if (metrics != _metrics ||
        emptyColumns != _emptyColumns ||
        columnGap != _columnGap ||
        besideGap != _besideGap) {
      _metrics = metrics;
      _emptyColumns = emptyColumns;
      _columnGap = columnGap;
      _besideGap = besideGap;
      markNeedsLayout();
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PlaceData) {
      child.parentData = _PlaceData();
    }
  }

  RenderBox? get _note => childCount > 1 ? lastChild : null;

  /// Whether the small text, beside the value of a column [width] wide, ends
  /// far enough from what is at the right.
  bool _fitsBeside(double width) {
    final (value, note) = (firstChild, _note);
    if (value == null || note == null) {
      return false;
    }
    final end =
        value.getMaxIntrinsicWidth(double.infinity) +
        _noteGap +
        note.getMaxIntrinsicWidth(double.infinity);
    return end <= _roomIn(width) + precisionErrorTolerance;
  }

  /// Where the small text of a column [width] wide has to end.
  double _roomIn(double width) {
    return width +
        _emptyColumns * (width + _columnGap) +
        _besideGap -
        _clearance;
  }

  double _heightIn(double width) {
    if (_note == null) {
      return _metrics.snap(TerminalTypography.bodyLine);
    }
    if (_fitsBeside(width)) {
      return _metrics.snap(_besideHeight);
    }
    return _metrics.snap(TerminalTypography.bodyLine) +
        _metrics.snap(TerminalTypography.smallLine);
  }

  @override
  double computeMinIntrinsicHeight(double width) => _heightIn(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightIn(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    return constraints.constrain(Size(width, _heightIn(width)));
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    size = constraints.constrain(Size(width, _heightIn(width)));
    final value = firstChild;
    value?.layout(const BoxConstraints(), parentUsesSize: true);
    final note = _note;
    if (value == null || note == null) {
      return;
    }
    if (_fitsBeside(width)) {
      _placeBeside(value, note);
    } else {
      _placeBelow(note, width);
    }
  }

  void _placeBeside(RenderBox value, RenderBox note) {
    final height = _metrics.snap(TerminalTypography.bodyLine);
    note.layout(
      BoxConstraints(minHeight: height, maxHeight: height),
      parentUsesSize: true,
    );
    final row = value.getDistanceToBaseline(TextBaseline.alphabetic) ?? 0;
    final own = note.getDistanceToBaseline(TextBaseline.alphabetic) ?? 0;
    _place(
      note,
      Offset(
        _metrics.snap(value.size.width + _noteGap),
        _metrics.snap(row - own),
      ),
    );
  }

  void _placeBelow(RenderBox note, double width) {
    note.layout(
      BoxConstraints.tightFor(
        width: width,
        height: _metrics.snap(TerminalTypography.smallLine),
      ),
      parentUsesSize: true,
    );
    // In the widest font, all of it may need more than there is up to what is
    // at the right: then it starts before its column.
    final left = _roomIn(width) - note.getMaxIntrinsicWidth(double.infinity);
    _place(
      note,
      Offset(
        _metrics.snap(min(0, left)),
        _metrics.snap(TerminalTypography.bodyLine),
      ),
    );
  }

  void _place(RenderBox child, Offset offset) {
    if (child.parentData case final _PlaceData data) {
      data.offset = offset;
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
