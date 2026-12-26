import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/bar_text/bar_text.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_center/whole_middle.dart';
import 'package:terminasks/ui/shared/whole_columns/whole_columns.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// A group of the bar of the heatmap: its name and its options, glued side by
/// side, of which one is chosen.
class HeatmapOptions<T> extends StatelessWidget {
  /// Creates the group called [name], whose parts have the keys of [partName].
  const HeatmapOptions({
    required this.name,
    required this.partName,
    required this.values,
    required this.codeOf,
    required this.labelOf,
    required this.chosen,
    required this.onChoose,
    super.key,
  });

  static const double _height = 26;
  static const double _gap = 10;

  // At each side of the name of an option.
  static const double _side = 10;

  /// What the group is, on the screen and to the screen reader.
  final String name;

  /// The name of the parts, as in `measure:done`.
  final String partName;

  /// The options, in order.
  final List<T> values;

  /// What the key of an option tells it by.
  final String Function(T value) codeOf;

  /// What is written on an option.
  final String Function(T value) labelOf;

  /// The option that is chosen.
  final T chosen;

  /// Asks for an option.
  final ValueChanged<T> onChoose;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    // The words are fixed ones, with no emoji, in a font of one width.
    final nameWidth = name.length * metrics.smallCharacter;
    final widths = [
      for (final value in values)
        labelOf(value).length * metrics.smallCharacter + 2 * _side,
    ];
    final optionsWidth = widths.fold<double>(0, (all, width) => all + width);
    return SizedBox(
      width: nameWidth + _gap + optionsWidth,
      height: metrics.snap(_height),
      child: WholeColumns(
        shares: [nameWidth, optionsWidth],
        gap: _gap,
        children: [
          // The group says it to the screen reader.
          ExcludeSemantics(
            child: WholeMiddle(
              child: BarText(
                name,
                color: colors.fg3,
                key: ValueKey('${partName}Label'),
              ),
            ),
          ),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: name,
            child: WholeColumns(
              key: ValueKey('${partName}s'),
              shares: widths,
              gap: 0,
              children: [
                for (final value in values)
                  _Option(
                    labelOf(value),
                    key: ValueKey('$partName:${codeOf(value)}'),
                    isChosen: value == chosen,
                    side: metrics.snap(_side),
                    onPressed: () => onChoose(value),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One option: lit when it is chosen or under the mouse.
class _Option extends StatelessWidget {
  const _Option(
    this.label, {
    required this.isChosen,
    required this.side,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool isChosen;
  final double side;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    final room =
        metrics.snap(HeatmapOptions._height) -
        metrics.snap(TerminalTypography.smallLine);
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      isChosen: isChosen,
      cornerRadius: TerminalCorners.control,
      builder: (_, states) {
        final isLit = isChosen || states.contains(WidgetState.hovered);
        return AnimatedContainer(
          // Today's app draws the bar again for another choice: only the mouse
          // changes it little by little.
          key: ValueKey(isChosen),
          duration: motion.hover,
          curve: motion.soft,
          height: metrics.snap(HeatmapOptions._height),
          padding: EdgeInsets.only(left: side, top: metrics.snap(room / 2)),
          decoration: BoxDecoration(
            color: isLit ? colors.bg3 : null,
            borderRadius: BorderRadius.circular(TerminalCorners.control),
          ),
          child: AnimatedDefaultTextStyle(
            duration: motion.hover,
            curve: motion.soft,
            style: typography.small.copyWith(
              color: isLit ? colors.fg : colors.fg2,
              fontWeight: isChosen ? FontWeight.w600 : null,
            ),
            child: Text(label, softWrap: false),
          ),
        );
      },
    );
  }
}
