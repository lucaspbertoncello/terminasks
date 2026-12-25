import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/help/help_lines.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/shared/whole_center/whole_middle.dart';
import 'package:terminasks/ui/shared/whole_columns/whole_columns.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The [helpLines] in two columns, read from left to right. The two lines side
/// by side have the height of the higher one.
class HelpList extends StatelessWidget {
  /// Creates the list.
  const HelpList({super.key});

  static const int _columns = 2;
  static const double _rowGap = 6;

  // In characters.
  static const double _columnGap = 3;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final gap = _columnGap * metrics.bodyCharacter;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var first = 0; first < helpLines.length; first += _columns) ...[
          if (first > 0) SizedBox(height: metrics.snap(_rowGap)),
          IntrinsicHeight(
            child: WholeColumns(
              shares: const [1, 1],
              gap: gap,
              children: [
                for (var index = first; index < first + _columns; index++)
                  if (index < helpLines.length)
                    _Line(helpLines[index], key: ValueKey('line:$index'))
                  else
                    // The last line may be alone.
                    const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The keys of a line and, beside them, what they do.
class _Line extends StatelessWidget {
  const _Line(this.line, {super.key});

  // In characters: the room of the keys, and what comes after it.
  static const double _keysWidth = 13;
  static const double _textGap = 2;

  static const double _keyGap = 4;

  final HelpLine line;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final keyGap = metrics.snap(_keyGap);
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: metrics.snap(_keysWidth * metrics.bodyCharacter),
            child: WholeMiddle(
              child: Wrap(
                spacing: keyGap,
                runSpacing: keyGap,
                children: [
                  for (final (index, key) in line.keys.indexed)
                    KeyCap(key, key: ValueKey('key:$index')),
                ],
              ),
            ),
          ),
          SizedBox(width: metrics.snap(_textGap * metrics.bodyCharacter)),
          Expanded(
            child: WholeMiddle(
              child: Text(
                line.text,
                key: const ValueKey('text'),
                style: typography.body.copyWith(color: colors.fg2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
