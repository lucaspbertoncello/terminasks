import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The label of a button and its key, each one in the middle of the height.
class ButtonContent extends StatelessWidget {
  /// Creates what a button of [height] shows inside its border.
  const ButtonContent({
    required this.label,
    required this.keyName,
    required this.ink,
    required this.isSmall,
    required this.isOnAccent,
    this.height = defaultHeight,
    super.key,
  });

  /// How high a button is, with its border, when nothing is said.
  static const double defaultHeight = 30;

  // The space before the key, beyond one character.
  static const double _keyGap = 2;

  /// The text of the button.
  final String label;

  /// The key that also does it, or null.
  final String? keyName;

  /// The color of the label.
  final Color ink;

  /// Whether the label is in the small size.
  final bool isSmall;

  /// Whether the ground is the accent, which also makes the label bold.
  final bool isOnAccent;

  /// How high the button is, with its border.
  final double height;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:metrics, :typography) = TerminalTheme.of(context);
    final keyName = this.keyName;
    final (style, line, character) = isSmall
        ? (
            typography.small,
            TerminalTypography.smallLine,
            metrics.smallCharacter,
          )
        : (typography.body, TerminalTypography.bodyLine, metrics.bodyCharacter);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: metrics.insetIn(height, size: line)),
          // It is what puts what comes after the label on a whole pixel.
          child: WholeWidth(
            child: Text(
              label,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: style.copyWith(
                color: ink,
                fontWeight: isOnAccent ? FontWeight.w600 : null,
              ),
            ),
          ),
        ),
        if (keyName != null)
          Padding(
            padding: EdgeInsets.only(
              left: metrics.snap(character + _keyGap),
              top: metrics.insetIn(height, size: KeyCap.size),
            ),
            child: KeyCap(
              keyName,
              isOnAccent: isOnAccent,
              key: const ValueKey('key'),
            ),
          ),
      ],
    );
  }
}
