import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Words of the line of the filters that are in no box, as its name and the
/// count.
class FilterWords extends StatelessWidget {
  /// Creates the words of [text].
  const FilterWords(this.text, {this.isFaint = false, super.key});

  /// What they say.
  final String text;

  /// Whether they are in the faintest ink.
  final bool isFaint;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return WholeWidth(
      child: Text(
        text,
        softWrap: false,
        style: typography.small.copyWith(
          color: isFaint ? colors.fg3 : colors.fg2,
        ),
      ),
    );
  }
}
