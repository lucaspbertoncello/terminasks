import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A few words of a bar, in one line of small text, as wide as they are in
/// whole pixels.
class BarText extends StatelessWidget {
  /// Creates [text] in [color].
  const BarText(this.text, {required this.color, super.key});

  /// What they say.
  final String text;

  /// The color of their ink.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final typography = TerminalTheme.of(context).typography;
    return WholeWidth(
      child: Text(
        text,
        softWrap: false,
        style: typography.small.copyWith(color: color),
      ),
    );
  }
}
