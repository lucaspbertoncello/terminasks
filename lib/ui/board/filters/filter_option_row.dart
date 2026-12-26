import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/option_line/option_line.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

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

  static const double _height = 30;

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
      builder: (_, states) => OptionLine(
        height: _height,
        isLit:
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused),
        isChosen: isChosen,
        duration: TerminalTheme.of(context).motion.option,
        child: _Parts(this),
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
