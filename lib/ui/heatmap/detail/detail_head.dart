import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The top of the summary: the name of the stretch and the button that goes to
/// the board.
class DetailHead extends StatelessWidget {
  /// Creates the top of the summary of [heatmap].
  const DetailHead({
    required this.heatmap,
    required this.onOpenBoard,
    super.key,
  });

  static const double _buttonHeight = 28;

  static const String _today = 'hoje';

  /// Whose stretch it names.
  final Heatmap heatmap;

  /// What the button does.
  final VoidCallback onOpenBoard;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final title = heatmap.title;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: metrics.snap(
              (_buttonHeight - TerminalTypography.bodyLine) / 2,
            ),
          ),
          child: Semantics(
            container: true,
            header: true,
            label: heatmap.saysToday ? '$title $_today' : title,
            excludeSemantics: true,
            child: _Title(title, saysToday: heatmap.saysToday),
          ),
        ),
        TerminalButton(
          key: const ValueKey('openBoard'),
          label: 'abrir no quadro',
          keyName: 'enter',
          height: _buttonHeight,
          onPressed: onOpenBoard,
        ),
      ],
    );
  }
}

/// The name of the stretch after a dash, and the word of today after it.
class _Title extends StatelessWidget {
  const _Title(this.title, {required this.saysToday});

  final String title;
  final bool saysToday;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    final style = typography.title.copyWith(color: colors.fg);
    return Row(
      key: const ValueKey('title'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '─ ',
                style: TextStyle(
                  color: colors.line2,
                  fontWeight: FontWeight.w400,
                ),
              ),
              TextSpan(text: saysToday ? '$title ' : title),
            ],
          ),
          softWrap: false,
          style: style,
        ),
        if (saysToday)
          Text(
            DetailHead._today,
            key: const ValueKey('today'),
            softWrap: false,
            style: style.copyWith(color: colors.green),
          ),
      ],
    );
  }
}
