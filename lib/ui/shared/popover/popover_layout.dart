import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Where a panel with the size [content] goes in a window with the size
/// [window]. The side it is on already is [isAbove], or null when it has none.
typedef PopoverPlace = Rect Function(
  Size content,
  Size window, {
  bool? isAbove,
});

/// Puts the panel of a popover where [placeOf] says, with every side on a whole
/// pixel. It fills the window, and the panel stays on the side of its owner
/// where it opened.
///
/// The panel gets the width of its widest line, so the other ones may stretch.
class PopoverLayout extends SingleChildRenderObjectWidget {
  /// Creates the place of the panel [child].
  const PopoverLayout({
    required this.anchor,
    required this.placeOf,
    required Widget super.child,
    super.key,
  });

  /// The owner of the panel, in the window.
  final Rect anchor;

  /// Where the panel goes.
  final PopoverPlace placeOf;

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

  // Decided by the first layout.
  bool? _isAbove;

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
          .tighten(width: _wholePlaceOf(Size(width, 0)).width),
      parentUsesSize: true,
    );
    final place = _wholePlaceOf(Size(width, panel.size.height));
    _isAbove ??= place.bottom <= _asked.anchor.top;
    panel.layout(BoxConstraints.tight(place.size), parentUsesSize: true);
    if (panel.parentData case final BoxParentData data) {
      data.offset = place.topLeft;
    }
  }

  Rect _wholePlaceOf(Size content) {
    final place = _asked.placeOf(content, size, isAbove: _isAbove);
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
