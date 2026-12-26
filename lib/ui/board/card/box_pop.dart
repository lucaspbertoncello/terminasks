import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/motion/pop_scale.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Makes [child] pop: it is large for an instant, and jumps back to its size.
class BoxPop extends StatefulWidget {
  /// Creates what pops each time that [count] grows.
  const BoxPop({required this.count, required this.child, super.key});

  /// How many times it popped. The first count makes nothing pop.
  final int count;

  /// What pops.
  final Widget child;

  @override
  State<BoxPop> createState() => _BoxPopState();
}

class _BoxPopState extends State<BoxPop> with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(BoxPop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count > oldWidget.count) {
      _pop
        ..duration = TerminalTheme.of(context).motion.checkPop
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _pop.drive(popScale(TerminalTheme.of(context).motion.back)),
      child: widget.child,
    );
  }
}
