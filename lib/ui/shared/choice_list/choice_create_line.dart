import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/choice_list/create_row.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The last line of a `ChoiceList`, which creates what [label] says instead of
/// choosing one. It stays lit while it is the chosen one.
class ChoiceCreateLine extends StatelessWidget {
  /// Creates the line that says [label].
  const ChoiceCreateLine({
    required this.label,
    required this.isChosen,
    required this.focusNode,
    required this.onPressed,
    super.key,
  });

  static const double _side = 10;
  static const double _gap = 10;

  /// What it creates.
  final String label;

  /// Whether that is what is chosen.
  final bool isChosen;

  /// The focus of the line.
  final FocusNode focusNode;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      isChosen: isChosen,
      hasFocusRing: false,
      focusNode: focusNode,
      cornerRadius: TerminalCorners.control,
      builder: (_, states) {
        final isLit =
            isChosen ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused);
        return AnimatedContainer(
          duration: motion.option,
          curve: motion.soft,
          height: CreateRow.heightIn(metrics),
          padding: EdgeInsets.symmetric(horizontal: metrics.snap(_side)),
          decoration: BoxDecoration(
            color: isLit ? tints.createGround : null,
            borderRadius: BorderRadius.circular(TerminalCorners.control),
          ),
          child: DefaultTextStyle(
            style: typography.small.copyWith(
              color: colors.accent,
              fontWeight: FontWeight.w600,
            ),
            child: CreateRow(
              gap: _gap,
              label: Text(
                label,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        );
      },
    );
  }
}
