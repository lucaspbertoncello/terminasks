import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/button/arrow_button.dart';
import 'package:terminasks/ui/shared/whole_center/whole_center.dart';
import 'package:terminasks/ui/shared/whole_center/whole_middle.dart';
import 'package:terminasks/ui/shared/whole_columns/whole_columns.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The year of the map, between the buttons that go to the one before and to
/// the one after.
class HeatmapYear extends StatelessWidget {
  /// Creates the group of [year].
  const HeatmapYear({required this.year, required this.onStep, super.key});

  static const double _width = 48;
  static const double _gap = 6;

  /// The year on the screen.
  final int year;

  /// Asks for the year that is that many after it: -1 or 1.
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    const columns = [_Arrow.side, _width, _Arrow.side];
    // A group of its own, for the year to be read between its two buttons.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SizedBox(
        width: columns[0] + _gap + columns[1] + _gap + columns[2],
        height: metrics.snap(_Arrow.side),
        child: WholeColumns(
          shares: columns,
          gap: _gap,
          children: [
            _Arrow(
              '«',
              key: const ValueKey('previousYear'),
              label: 'Ano anterior',
              onPressed: () => onStep(-1),
            ),
            WholeMiddle(
              child: SizedBox(
                key: const ValueKey('year'),
                height: metrics.snap(TerminalTypography.smallLine),
                child: WholeCenter(
                  child: Text(
                    '$year',
                    softWrap: false,
                    style: typography.compactTitle.copyWith(color: colors.fg),
                  ),
                ),
              ),
            ),
            _Arrow(
              '»',
              key: const ValueKey('nextYear'),
              label: 'Próximo ano',
              onPressed: () => onStep(1),
            ),
          ],
        ),
      ),
    );
  }
}

/// A square button that goes one year back or forth.
class _Arrow extends StatelessWidget {
  const _Arrow(
    this.glyph, {
    required this.label,
    required this.onPressed,
    super.key,
  });

  static const double side = 28;

  final String glyph;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ArrowButton(
      glyph,
      semanticLabel: label,
      textStyle: TerminalTheme.of(context).typography.small,
      onPressed: onPressed,
    );
  }
}
