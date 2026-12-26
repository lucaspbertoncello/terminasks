import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The title after a faint dash, which the screen reader does not say.
class NotesHeading extends StatelessWidget {
  /// Creates the heading of [title].
  const NotesHeading(this.title, {super.key});

  static const String _dash = '─ ';

  /// What is on screen.
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final style = theme.typography.body.copyWith(
      fontWeight: FontWeight.w600,
      color: theme.colors.fg,
    );
    return Semantics(
      container: true,
      header: true,
      label: title,
      excludeSemantics: true,
      child: WholeWidth(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: _dash,
                style: TextStyle(
                  color: theme.colors.line2,
                  fontWeight: FontWeight.w400,
                ),
              ),
              TextSpan(text: title),
            ],
          ),
          softWrap: false,
          style: style,
          // The dash may come from another font, which would make the line
          // higher.
          strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
        ),
      ),
    );
  }
}
