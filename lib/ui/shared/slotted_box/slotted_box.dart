import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// What every box with its children in slots does with them, once its layout
/// put each one in its place: paints them and hands them the presses, there.
mixin SlottedBox<SlotType>
    on RenderBox, SlottedContainerRenderObjectMixin<SlotType, RenderBox> {
  /// Where [child] is in the box: where the layout put it, unless the box knows
  /// better.
  @protected
  Offset placeOf(RenderBox child) {
    return switch (child.parentData) {
      BoxParentData(:final offset) => offset,
      _ => Offset.zero,
    };
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(child, offset + placeOf(child));
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return children.any(
      (child) => result.addWithPaintOffset(
        offset: placeOf(child),
        position: position,
        hitTest: (result, position) =>
            child.hitTest(result, position: position),
      ),
    );
  }
}
