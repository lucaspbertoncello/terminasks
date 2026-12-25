import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Puts its child in the middle of the room, starting on a whole physical
/// pixel. It takes the whole room.
class WholeCenter extends StatelessWidget {
  /// Centers [child], held by [limits].
  const WholeCenter({
    required this.child,
    this.limits = const BoxConstraints(),
    super.key,
  });

  /// How small and how large the child may be. With none, it is as large as it
  /// wants, up to the room.
  final BoxConstraints limits;

  /// What is in the middle.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomSingleChildLayout(
      delegate: _Middle(TerminalTheme.of(context).metrics, limits),
      child: child,
    );
  }
}

class _Middle extends SingleChildLayoutDelegate {
  const _Middle(this._metrics, this._limits);

  final TerminalMetrics _metrics;
  final BoxConstraints _limits;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return constraints.loosen().enforce(_limits);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    return Offset(
      _metrics.snap((size.width - childSize.width) / 2),
      _metrics.snap((size.height - childSize.height) / 2),
    );
  }

  @override
  bool shouldRelayout(_Middle oldDelegate) {
    return _metrics != oldDelegate._metrics || _limits != oldDelegate._limits;
  }
}
