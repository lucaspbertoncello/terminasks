import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';
import 'package:terminasks/ui/shared/motion/hidden_window.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Makes the tab of a day jump each time a task goes there.
///
/// A tab that was not on the screen then does not jump later.
class TabJump extends StatefulWidget {
  /// Creates the jumps of [child], the tab of [day].
  const TabJump({
    required this.day,
    required this.pulse,
    required this.child,
    super.key,
  });

  static const double _height = 5;

  /// The day of the tab.
  final Day day;

  /// The last jump of a tab, which may be of another one.
  final DayPulse? pulse;

  /// The tab.
  final Widget child;

  @override
  State<TabJump> createState() => _TabJumpState();
}

class _TabJumpState extends State<TabJump> with SingleTickerProviderStateMixin {
  late final AnimationController _jump = AnimationController(
    vsync: this,
    value: 1,
  );
  late final HiddenWindow _window;

  @override
  void initState() {
    super.initState();
    _window = HiddenWindow(onHide: () => _jump.value = 1);
  }

  @override
  void didUpdateWidget(TabJump oldWidget) {
    super.didUpdateWidget(oldWidget);
    final TabJump(:day, :pulse) = widget;
    if (day != oldWidget.day) {
      _jump.value = 1;
    } else if (pulse != oldWidget.pulse &&
        pulse?.day == day &&
        !_window.isHidden) {
      _jump
        ..duration = TerminalTheme.of(context).motion.tabPulse
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _window.dispose();
    _jump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MatrixTransition(
      animation: _jump.drive(
        CurveTween(curve: TerminalTheme.of(context).motion.glide),
      ),
      onTransform: (way) {
        // Up in the first half of the way, and back in the other one.
        final part = 1 - (2 * way - 1).abs();
        return Matrix4.translationValues(0, -TabJump._height * part, 0);
      },
      child: widget.child,
    );
  }
}
