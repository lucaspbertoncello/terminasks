import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/heatmap/heat_row.dart';
import 'package:terminasks/ui/heatmap/detail/count_bar.dart';
import 'package:terminasks/ui/shared/tag/category_ink.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// One count of the summary: its name, a bar and the number.
///
/// The bar has no words: the screen reader hears the name and the number.
class CountLine extends StatelessWidget {
  /// Creates the line of [row].
  const CountLine({required this.row, super.key});

  // In characters of the small text.
  static const int _nameLetters = 14;
  static const int _countLetters = 4;

  static const double _gap = 12;
  static const double _barTop = 8;

  /// What it counts.
  final HeatRow row;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final (:name, :color, :count, :sixteenths) = row;
    final nameWidth = metrics.snap(_nameLetters * metrics.smallCharacter);
    // Those letters measure a hair more than as many characters: their room
    // ends on the whole pixel after them, so that the last one is not cut.
    final nameRoom = metrics.snap(
      _nameLetters * metrics.smallCharacter + metrics.hairline,
    );
    final countWidth = metrics.snap(_countLetters * metrics.smallCharacter);
    final gap = metrics.snap(_gap);
    // The letters start at the top of the line and go past its foot.
    final letters = metrics.snap(TerminalTypography.bodyLine);
    // A weekday is not of a category, and neither is `sem categoria`.
    final ofCategory = color == null ? null : categoryInk(color, colors);
    return Semantics(
      container: true,
      label: '$name: $count',
      excludeSemantics: true,
      child: SizedBox(
        height: metrics.snap(TerminalTypography.smallLine),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              top: 0,
              width: nameRoom,
              height: letters,
              child: _Name(name, ink: ofCategory ?? colors.fg2),
            ),
            Positioned(
              left: nameWidth + gap,
              right: countWidth + gap,
              top: metrics.snap(_barTop),
              height: metrics.snap(CountBar.height),
              child: CountBar(
                key: const ValueKey('bar'),
                sixteenths: sixteenths,
                color: ofCategory ?? colors.accent,
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              width: countWidth,
              height: letters,
              child: _Count(count),
            ),
          ],
        ),
      ),
    );
  }
}

/// The name of what is counted, cut where its room ends.
class _Name extends StatelessWidget {
  const _Name(this.name, {required this.ink});

  final String name;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Text(
      name,
      key: const ValueKey('name'),
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: TerminalTheme.of(context).typography.spacedSmall
          .copyWith(color: ink),
    );
  }
}

/// The number, at the right side of its room.
class _Count extends StatelessWidget {
  const _Count(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return Text(
      '$count',
      key: const ValueKey('count'),
      softWrap: false,
      textAlign: TextAlign.right,
      style: typography.spacedSmall.copyWith(
        color: colors.fg,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
