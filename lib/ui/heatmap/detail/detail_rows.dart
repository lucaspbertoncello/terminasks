import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/heatmap/heat_row.dart';
import 'package:terminasks/ui/heatmap/detail/count_line.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The counts of a section, one on each line.
class DetailRows extends StatelessWidget {
  /// Creates the lines of [rows], whose parts are called [keyPrefix] and their
  /// place.
  const DetailRows({required this.rows, required this.keyPrefix, super.key});

  /// What is counted; with nothing, it is said.
  final List<HeatRow> rows;

  /// What each line is called, before its place.
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    // Only the categories may have nothing: a week has its seven days.
    if (rows.isEmpty) {
      return Text(
        'nada feito neste período.',
        key: const ValueKey('nothing:0'),
        style: typography.spacedSmall.copyWith(color: colors.fg3),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, row) in rows.indexed)
          CountLine(key: ValueKey('$keyPrefix:$index'), row: row),
      ],
    );
  }
}
