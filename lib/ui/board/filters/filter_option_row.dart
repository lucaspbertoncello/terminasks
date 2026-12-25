import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// A line of the list of a facet: the mark, the name and how many tasks it
/// would bring.
class FilterOptionRow extends StatelessWidget {
  /// Creates the line of an option.
  const FilterOptionRow({
    required this.name,
    required this.spokenName,
    required this.isChosen,
    required this.focusNode,
    required this.onPressed,
    this.count,
    super.key,
  });

  /// The name as it is drawn.
  final Widget name;

  /// The name that the screen reader says.
  final String spokenName;

  /// Whether the option is chosen.
  final bool isChosen;

  /// The focus of the line.
  final FocusNode focusNode;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  /// How many tasks it would bring; null shows no number.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final count = this.count;
    return Pressable(
      onPressed: () {
        // It stays in the list, on the line that was chosen.
        focusNode.requestFocus();
        onPressed();
      },
      semanticLabel: count == null ? spokenName : '$spokenName, $count',
      isToggled: isChosen,
      hasFocusRing: false,
      focusNode: focusNode,
      cornerRadius: TerminalCorners.control,
      builder: (_, states) => _Line(
        this,
        isLit:
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused),
      ),
    );
  }
}

/// What is seen of a [FilterOptionRow], lit under the mouse or with the focus.
class _Line extends StatelessWidget {
  const _Line(this.row, {required this.isLit});

  static const double _height = 30;
  static const double _side = 10;

  final FilterOptionRow row;
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    final room =
        metrics.snap(_height) - metrics.snap(TerminalTypography.smallLine);
    final side = metrics.snap(_side);
    return AnimatedContainer(
      duration: motion.option,
      curve: motion.soft,
      height: metrics.snap(_height),
      padding: EdgeInsets.fromLTRB(side, metrics.snap(room / 2), side, 0),
      decoration: BoxDecoration(
        color: isLit ? colors.bg3 : null,
        borderRadius: BorderRadius.circular(TerminalCorners.control),
      ),
      child: AnimatedDefaultTextStyle(
        duration: motion.option,
        curve: motion.soft,
        style: typography.small.copyWith(
          color: isLit || row.isChosen ? colors.fg : colors.fg2,
        ),
        child: _Parts(row),
      ),
    );
  }
}

/// The mark, the name and the number of a line, side by side.
class _Parts extends StatelessWidget {
  const _Parts(this.row);

  static const double _gap = 10;
  static const double _countRoom = 16;

  final FilterOptionRow row;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final gap = SizedBox(width: metrics.snap(_gap));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WholeWidth(
          key: const ValueKey('box'),
          child: Text(
            row.isChosen ? '[x]' : '[ ]',
            softWrap: false,
            style: TextStyle(color: row.isChosen ? colors.accent : colors.fg3),
          ),
        ),
        gap,
        KeyedSubtree(key: const ValueKey('name'), child: row.name),
        if (row.count case final count?) ...[
          gap,
          const Spacer(),
          Padding(
            key: const ValueKey('count'),
            padding: EdgeInsets.only(left: metrics.snap(_countRoom)),
            child: WholeWidth(
              child: Text(
                '$count',
                softWrap: false,
                style: TextStyle(color: colors.fg3),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
