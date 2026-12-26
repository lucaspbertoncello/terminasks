import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A title after the `─ ` that goes on from the border beside it, in one line.
class DashedTitle extends StatelessWidget {
  /// Writes [title] in [style], after the dash.
  const DashedTitle(
    this.title, {
    required this.style,
    this.titleStyle,
    this.dashColor,
    this.keepsLine = false,
    super.key,
  });

  static const String _dash = '─ ';

  /// What comes after the dash.
  final String title;

  /// The style of the line.
  final TextStyle style;

  /// What the title changes in [style], when the line is in the ink of what is
  /// around the title.
  final TextStyle? titleStyle;

  /// The ink of the dash, the one of a strong line when it is not given.
  final Color? dashColor;

  /// Whether the line keeps the height of [style]: the dash may come from
  /// another font, which would make it higher.
  final bool keepsLine;

  @override
  Widget build(BuildContext context) {
    final color = dashColor ?? TerminalTheme.of(context).colors.line2;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: _dash,
            style: TextStyle(color: color, fontWeight: FontWeight.w400),
          ),
          TextSpan(text: title, style: titleStyle),
        ],
      ),
      softWrap: false,
      style: style,
      strutStyle: keepsLine
          ? StrutStyle.fromTextStyle(style, forceStrutHeight: true)
          : null,
    );
  }
}
