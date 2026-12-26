import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:terminasks/ui/shared/text_areas/area_pieces.dart';
import 'package:terminasks/ui/shared/text_areas/area_text.dart';
import 'package:terminasks/ui/shared/text_areas/text_area.dart';
import 'package:terminasks/ui/shared/text_areas/text_area_parent_data.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Puts what is drawn for each area of a text where the letters of the area are,
/// and paints the letters over it.
class RenderTextWithAreas extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, TextAreaParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, TextAreaParentData>,
        RelayoutWhenSystemFontsChangeMixin {
  /// Creates the drawing of [text], with [_sides] beside it.
  RenderTextWithAreas(
    TextSpan text, {
    required StrutStyle strut,
    required this._sides,
    required this._metrics,
  }) : _written = AreaText(text, strut: strut);

  final AreaText _written;
  double _sides;
  TerminalMetrics _metrics;

  /// What is written, with the lines across it.
  TextSpan get text => _written.text;

  /// Where the first line starts, from the corner of the box.
  Offset get start => Offset(_sides, 0);

  /// Takes what is written now, and how high its lines are.
  void update(TextSpan text, {required StrutStyle strut}) {
    switch (_written.update(text, strut: strut)) {
      case RenderComparison.identical:
        break;
      case RenderComparison.metadata || RenderComparison.paint:
        markNeedsPaint();
      case RenderComparison.layout:
        markNeedsLayout();
    }
  }

  /// The room on each side of the text, where its areas still are.
  set sides(double value) {
    if (value != _sides) {
      _sides = value;
      markNeedsLayout();
    }
  }

  /// The measures of the screen, which keep the pieces on whole pixels.
  set metrics(TerminalMetrics value) {
    if (value != _metrics) {
      _metrics = value;
      markNeedsLayout();
    }
  }

  @override
  void systemFontsDidChange() {
    super.systemFontsDidChange();
    _written.forgetFonts();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! TextAreaParentData) {
      child.parentData = TextAreaParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    return _written.laidIn(double.infinity).minIntrinsicWidth + 2 * _sides;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return _written.laidIn(double.infinity).maxIntrinsicWidth + 2 * _sides;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    return _written.laidIn(_roomIn(width)).height;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    return _written.laidIn(_roomIn(width)).height;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final Size(:width, :height) = _written
        .laidIn(_roomIn(constraints.maxWidth))
        .size;
    return constraints.constrain(Size(width + 2 * _sides, height));
  }

  @override
  void performLayout() {
    size = computeDryLayout(constraints);
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (child.parentData case final TextAreaParentData data) {
        final pieces = switch (data.area) {
          final area? => piecesOf(area),
          null => const <Rect>[],
        };
        final bounds = boundsOf(pieces);
        data.offset = bounds.topLeft;
        child.layout(BoxConstraints.tight(bounds.size));
        // The same ones would only paint it again.
        if (!listEquals(pieces, data.pieces?.value)) {
          data.pieces?.value = pieces;
        }
      }
    }
  }

  /// Where [area] is: one rectangle for each line it takes, from the corner of
  /// the box.
  List<Rect> piecesOf(TextArea area) {
    final pieces = _written.piecesOf(
      area,
      width: _roomIn(constraints.maxWidth),
      metrics: _metrics,
    );
    return [for (final piece in pieces) piece.shift(start)];
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var isHit = false;
    // All of them: the ones below light up too, and the first to be found has
    // the click and the cursor.
    for (var child = lastChild; child != null; child = childBefore(child)) {
      final data = child.parentData;
      if (data is! TextAreaParentData || !data.isAt(position)) {
        continue;
      }
      final area = child;
      final isOn = result.addWithPaintOffset(
        offset: data.offset,
        position: position,
        hitTest: (result, local) => area.hitTest(result, position: local),
      );
      isHit = isHit || isOn;
    }
    return isHit;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
    _written.paint(
      context.canvas,
      offset + start,
      width: _roomIn(constraints.maxWidth),
      metrics: _metrics,
    );
  }

  /// What is left for the letters in a box of [width].
  double _roomIn(double width) => math.max(0, width - 2 * _sides);

  @override
  void dispose() {
    _written.dispose();
    super.dispose();
  }
}
