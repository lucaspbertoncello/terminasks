import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/bar_text/bar_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Words of the line of the filters that do not change with the mouse: its
/// name, the one of each button and the count.
class FilterWords extends StatelessWidget {
  /// Creates the words of [text].
  const FilterWords(this.text, {this.isFaint = false, super.key});

  /// What they say.
  final String text;

  /// Whether they are in the faintest ink.
  final bool isFaint;

  @override
  Widget build(BuildContext context) {
    final colors = TerminalTheme.of(context).colors;
    return BarText(text, color: isFaint ? colors.fg3 : colors.fg2);
  }
}
