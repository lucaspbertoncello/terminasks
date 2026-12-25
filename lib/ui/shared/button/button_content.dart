import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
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
    super.key,
  });

  /// How high every button is, with its border.
  static const double height = 30;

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
          padding: EdgeInsets.only(top: _topOf(line, metrics)),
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
              top: _topOf(KeyCap.size, metrics),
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

  /// Where what is [size] high starts, inside the border of the button.
  double _topOf(double size, TerminalMetrics metrics) {
    final room = metrics.snap(height) - metrics.snap(size);
    return metrics.snap(room / 2) - metrics.hairline;
  }
}
