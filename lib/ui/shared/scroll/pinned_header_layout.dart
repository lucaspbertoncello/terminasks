import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/slotted_box/slotted_box.dart';

/// The parts of a [PinnedHeaderLayout].
enum PinnedHeaderSlot {
  /// What goes under the header.
  content,

  /// What stays at the top.
  header,
}

/// Puts a header over its content, and keeps the header at the top of what
/// scrolls while the content goes under it.
///
/// It goes inside a vertical scroll view, so that the wheel and two fingers
/// scroll over the header too. The header hides what is under it and takes its
/// presses; it has to paint its own ground.
class PinnedHeaderLayout
    extends SlottedMultiChildRenderObjectWidget<PinnedHeaderSlot, RenderBox> {
  /// Creates the place of [header] and of [content], as wide as each other.
  const PinnedHeaderLayout({
    required this.header,
    required this.content,
    super.key,
  });

  /// What stays at the top.
  final Widget header;

  /// What goes under it.
  final Widget content;

  @override
  Iterable<PinnedHeaderSlot> get slots => PinnedHeaderSlot.values;

  @override
  Widget childForSlot(PinnedHeaderSlot slot) => switch (slot) {
    PinnedHeaderSlot.content => content,
    PinnedHeaderSlot.header => header,
  };

  @override
  SlottedContainerRenderObjectMixin<PinnedHeaderSlot, RenderBox>
  createRenderObject(BuildContext context) {
    return _RenderPinnedHeader(Scrollable.of(context).position);
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderPinnedHeader).position = Scrollable.of(context)
        .position;
  }
}

// The viewport paints it again each time it scrolls: nothing to listen to.
class _RenderPinnedHeader extends RenderBox
    with
        SlottedContainerRenderObjectMixin<PinnedHeaderSlot, RenderBox>,
        SlottedBox<PinnedHeaderSlot> {
  _RenderPinnedHeader(this._position);

  ScrollPosition _position;

  set position(ScrollPosition value) {
    if (value != _position) {
      _position = value;
      markNeedsPaint();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    return children.fold(0, (widest, child) {
      return max(widest, child.getMinIntrinsicWidth(height));
    });
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return children.fold(0, (widest, child) {
      return max(widest, child.getMaxIntrinsicWidth(height));
    });
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    return children.fold(0, (sum, child) {
      return sum + child.getMinIntrinsicHeight(width);
    });
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    return children.fold(0, (sum, child) {
      return sum + child.getMaxIntrinsicHeight(width);
    });
  }

  @override
  void performLayout() {
    final header = childForSlot(PinnedHeaderSlot.header);
    final content = childForSlot(PinnedHeaderSlot.content);
    if (header == null || content == null) {
      size = constraints.smallest;
      return;
    }
    final across = BoxConstraints.tightFor(width: constraints.maxWidth);
    header.layout(across, parentUsesSize: true);
    content.layout(across, parentUsesSize: true);
    if (content.parentData case final BoxParentData data) {
      data.offset = Offset(0, header.size.height);
    }
    size = constraints.constrain(
      Size(constraints.maxWidth, header.size.height + content.size.height),
    );
  }

  // The header last, over the content.
  @override
  void paint(PaintingContext context, Offset offset) {
    for (final slot in PinnedHeaderSlot.values) {
      if (childForSlot(slot) case final child?) {
        context.paintChild(child, offset + placeOf(child));
      }
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final header = childForSlot(PinnedHeaderSlot.header);
    final content = childForSlot(PinnedHeaderSlot.content);
    if (header == null || content == null) {
      return false;
    }
    final top = placeOf(header).dy;
    final isOnHeader =
        position.dy >= top && position.dy < top + header.size.height;
    final child = isOnHeader ? header : content;
    return result.addWithPaintOffset(
      offset: placeOf(child),
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final Offset(:dx, :dy) = placeOf(child);
    transform.translateByDouble(dx, dy, 0, 1);
  }

  // The header is as far down as it takes for it to be seen at the top.
  @override
  Offset placeOf(RenderBox child) {
    if (child == childForSlot(PinnedHeaderSlot.header)) {
      final pixels = _position.hasPixels ? _position.pixels : 0.0;
      final last = max(0.0, size.height - child.size.height);
      return Offset(0, pixels.clamp(0.0, last));
    }
    return super.placeOf(child);
  }
}
