import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// As wide as its room, with its child in the middle of the height, starting on
/// a whole physical pixel. Unlike `WholeCenter`, it asks for the height of the
/// child.
class WholeMiddle extends SingleChildRenderObjectWidget {
  /// Puts [child] in the middle.
  const WholeMiddle({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderWholeMiddle(TerminalTheme.of(context).metrics);
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final metrics = TerminalTheme.of(context).metrics;
    (renderObject as _RenderWholeMiddle).metrics = metrics;
  }
}

class _RenderWholeMiddle extends RenderShiftedBox {
  _RenderWholeMiddle(this._metrics) : super(null);

  TerminalMetrics _metrics;

  set metrics(TerminalMetrics value) {
    if (value == _metrics) {
      return;
    }
    _metrics = value;
    markNeedsLayout();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child?.getDryLayout(constraints.widthConstraints());
    return constraints.constrain(size ?? Size.zero);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints.widthConstraints(), parentUsesSize: true);
    size = constraints.constrain(child.size);
    if (child.parentData case final BoxParentData data) {
      data.offset = Offset(
        0,
        _metrics.snap((size.height - child.size.height) / 2),
      );
    }
  }
}
