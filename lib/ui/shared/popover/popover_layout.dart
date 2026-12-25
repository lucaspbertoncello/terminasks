import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/popover/popover_placement.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Puts the panel of a popover where [popoverRect] says, with every side on a
/// whole pixel. It fills the window.
///
/// The panel gets the width of its widest line, so the other ones may stretch.
class PopoverLayout extends SingleChildRenderObjectWidget {
  /// Creates the place of the panel [child].
  const PopoverLayout({
    required this.anchor,
    required this.gap,
    required this.minWidth,
    required this.mayOpenUpwards,
    required Widget super.child,
    super.key,
  });

  /// Where the panel hangs from, in the window.
  final Rect anchor;

  /// How far from the [anchor] the panel starts.
  final double gap;

  /// The least width of the panel.
  final double minWidth;

  /// Whether the panel may go above the [anchor].
  final bool mayOpenUpwards;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderPopoverLayout(this, TerminalTheme.of(context).metrics);
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderPopoverLayout).update(
      this,
      TerminalTheme.of(context).metrics,
    );
  }
}

class _RenderPopoverLayout extends RenderShiftedBox {
  _RenderPopoverLayout(this._asked, this._metrics) : super(null);

  PopoverLayout _asked;
  TerminalMetrics _metrics;

  void update(PopoverLayout asked, TerminalMetrics metrics) {
    _asked = asked;
    _metrics = metrics;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    final panel = child;
    if (panel == null) {
      return;
    }
    final width = _wholeAround(panel.getMaxIntrinsicWidth(double.infinity));
    // Its height comes from the width that it will have.
    panel.layout(
      BoxConstraints(maxHeight: size.height)
          .tighten(width: _placeOf(Size(width, 0)).width),
      parentUsesSize: true,
    );
    final place = _placeOf(Size(width, panel.size.height));
    panel.layout(BoxConstraints.tight(place.size), parentUsesSize: true);
    if (panel.parentData case final BoxParentData data) {
      data.offset = place.topLeft;
    }
  }

  Rect _placeOf(Size content) {
    final PopoverLayout(:anchor, :gap, :minWidth, :mayOpenUpwards) = _asked;
    final place = popoverRect(
      anchor: anchor,
      content: content,
      window: size,
      gap: gap,
      minWidth: minWidth,
      mayOpenUpwards: mayOpenUpwards,
    );
    return Rect.fromLTWH(
      _metrics.snap(place.left),
      _metrics.snap(place.top),
      _metrics.snap(place.width),
      _metrics.snap(place.height),
    );
  }

  /// The least whole pixels that hold [width]: one less would cut a text.
  double _wholeAround(double width) {
    final nearest = _metrics.snap(width);
    return nearest + precisionErrorTolerance >= width
        ? nearest
        : nearest + _metrics.hairline;
  }
}
