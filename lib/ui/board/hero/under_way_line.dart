import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// How many are under way, hanging from the count of the done ones like a
/// branch of a tree listing.
class UnderWayLine extends StatelessWidget {
  /// Creates the line that tells [count].
  const UnderWayLine(this.count, {super.key});

  // The corner: its size, where it is and how far the text is from it.
  static const Size _corner = Size(12, 9);
  static const Offset _cornerAt = Offset(3, 2);
  static const double _cornerGap = 8;

  /// How many tasks are under way.
  final int count;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final side = BorderSide(color: colors.fg3, width: metrics.hairline);
    return Row(
      key: const ValueKey('doing'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: metrics.snap(_cornerAt.dx),
            top: metrics.snap(_cornerAt.dy),
            right: metrics.snap(_cornerGap),
          ),
          child: SizedBox(
            width: metrics.snap(_corner.width),
            height: metrics.snap(_corner.height),
            // One box for each side: two sides of one border meet on a
            // diagonal, which leaves the pixel of the corner paler.
            child: DecoratedBox(
              decoration: BoxDecoration(border: Border(left: side)),
              child: DecoratedBox(
                decoration: BoxDecoration(border: Border(bottom: side)),
              ),
            ),
          ),
        ),
        Text(
          '$count em progresso',
          softWrap: false,
          style: typography.small.copyWith(
            color: count == 0 ? colors.fg3 : colors.fg2,
          ),
        ),
      ],
    );
  }
}
