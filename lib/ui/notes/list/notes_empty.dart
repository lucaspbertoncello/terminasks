import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What the list says when nothing was written yet.
class NotesEmpty extends StatelessWidget {
  /// Creates the words.
  const NotesEmpty({super.key});

  static const double _above = 28;
  static const double _side = 10;
  static const String _start = 'nenhuma nota ainda.\ncrie a primeira com ';
  static const String _button = '+ nota';
  static const String _end = '.';

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final colors = theme.colors;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: metrics.snap(_side),
        vertical: metrics.snap(_above),
      ),
      child: Text.rich(
        key: const ValueKey('empty'),
        TextSpan(
          children: [
            const TextSpan(text: _start),
            TextSpan(
              text: _button,
              style: TextStyle(fontWeight: FontWeight.w600, color: colors.fg2),
            ),
            const TextSpan(text: _end),
          ],
        ),
        style: theme.typography.body.copyWith(color: colors.fg3),
      ),
    );
  }
}
