import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/dashed_title.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The title after a faint dash, which the screen reader does not say.
class NotesHeading extends StatelessWidget {
  /// Creates the heading of [title].
  const NotesHeading(this.title, {super.key});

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
        child: DashedTitle(title, style: style, keepsLine: true),
      ),
    );
  }
}
