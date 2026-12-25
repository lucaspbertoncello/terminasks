import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The cross that closes the form.
class CloseCross extends StatelessWidget {
  /// Creates the button.
  const CloseCross({required this.onPressed, super.key});

  static const double _side = 30;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: onPressed,
      semanticLabel: 'Fechar',
      cornerRadius: TerminalCorners.control,
      builder: (_, states) =>
          _Face(isHovered: states.contains(WidgetState.hovered)),
    );
  }
}

/// What the button draws.
class _Face extends StatelessWidget {
  const _Face({required this.isHovered});

  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    final side = metrics.snap(CloseCross._side);
    return AnimatedContainer(
      duration: motion.button,
      curve: motion.soft,
      width: side,
      height: side,
      decoration: BoxDecoration(
        color: isHovered ? colors.bg3 : null,
        borderRadius: BorderRadius.circular(TerminalCorners.control),
      ),
      child: AnimatedDefaultTextStyle(
        duration: motion.button,
        curve: motion.soft,
        style: typography.body.copyWith(
          color: isHovered ? colors.fg : colors.fg3,
        ),
        child: const Center(child: TerminalGlyph(TerminalGlyphShape.close)),
      ),
    );
  }
}
