import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Brings the agenda up to its place as it takes the place of the board.
class AgendaEntrance extends StatelessWidget {
  /// Moves [child] up as it appears.
  const AgendaEntrance({required this.child, super.key});

  // From how far below it comes.
  static const double _way = 8;

  /// The agenda.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = TerminalTheme.of(context).motion;
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: motion.agendaIn,
      curve: motion.glide,
      builder: (_, shown, agenda) => Opacity(
        opacity: shown,
        child: Transform.translate(
          offset: Offset(0, (1 - shown) * _way),
          child: agenda,
        ),
      ),
      child: child,
    );
  }
}
