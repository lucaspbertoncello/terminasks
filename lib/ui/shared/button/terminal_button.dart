import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// A button with a label inside a border, and the key that does the same.
class TerminalButton extends StatelessWidget {
  /// Creates a button that draws [label].
  const TerminalButton({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    this.keyName,
    this.semanticLabel,
    this.hasInitialFocus = false,
    super.key,
  });

  static const double _height = 30;
  static const double _disabledOpacity = 0.4;

  // At each side, in characters.
  static const double _padding = 1.2;

  // Between the label and the key, besides one character.
  static const double _keyGap = 2;

  /// What the button says.
  final String label;

  /// What a click, Enter or Space does; null disables the button.
  final VoidCallback? onPressed;

  /// Whether it is the main action of the screen, filled with the accent.
  final bool isPrimary;

  /// The key that does the same, drawn after the label; null when none does.
  final String? keyName;

  /// What the screen reader says in place of [label].
  final String? semanticLabel;

  /// Whether it takes the focus when it first appears.
  final bool hasInitialFocus;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? label,
      hasInitialFocus: hasInitialFocus,
      cornerRadius: TerminalCorners.control,
      builder: (_, states) {
        final (:ground, :border) = _colorsIn(
          theme,
          isHovered: states.contains(WidgetState.hovered),
        );
        return Opacity(
          opacity: states.contains(WidgetState.disabled) ? _disabledOpacity : 1,
          child: AnimatedContainer(
            duration: theme.motion.button,
            curve: theme.motion.soft,
            height: metrics.snap(_height),
            // The container adds the border to this.
            padding: EdgeInsets.symmetric(
              horizontal: metrics.snap(_padding * metrics.bodyCharacter),
            ),
            decoration: BoxDecoration(
              color: ground,
              border: Border.all(color: border, width: metrics.hairline),
              borderRadius: BorderRadius.circular(TerminalCorners.control),
            ),
            child: _ButtonContent(
              label: label,
              keyName: keyName,
              isPrimary: isPrimary,
            ),
          ),
        );
      },
    );
  }

  ({Color? ground, Color border}) _colorsIn(
    TerminalThemeData theme, {
    required bool isHovered,
  }) {
    final colors = theme.colors;
    if (isPrimary) {
      final ground = isHovered ? theme.tints.primaryHover : colors.accent;
      // Its border does not show: it has the color of what is behind it.
      return (ground: ground, border: ground);
    }
    return isHovered
        ? (ground: colors.bg3, border: colors.fg3)
        : (ground: null, border: colors.line2);
  }
}

/// The label of a [TerminalButton] and its key, each one in the middle of the
/// height.
class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.keyName,
    required this.isPrimary,
  });

  final String label;
  final String? keyName;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final keyName = this.keyName;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: _topOf(TerminalTypography.bodyLine, metrics),
          ),
          // It is what puts what comes after the label on a whole pixel.
          child: WholeWidth(
            child: Text(
              label,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: typography.body.copyWith(
                color: isPrimary ? colors.onAccent : colors.fg,
                fontWeight: isPrimary ? FontWeight.w600 : null,
              ),
            ),
          ),
        ),
        if (keyName != null)
          Padding(
            padding: EdgeInsets.only(
              left: metrics.snap(
                metrics.bodyCharacter + TerminalButton._keyGap,
              ),
              top: _topOf(KeyCap.size, metrics),
            ),
            child: KeyCap(
              keyName,
              isOnAccent: isPrimary,
              key: const ValueKey('key'),
            ),
          ),
      ],
    );
  }

  /// Where what is [height] high starts, inside the border of the button.
  double _topOf(double height, TerminalMetrics metrics) {
    final room = metrics.snap(TerminalButton._height) - metrics.snap(height);
    return metrics.snap(room / 2) - metrics.hairline;
  }
}
