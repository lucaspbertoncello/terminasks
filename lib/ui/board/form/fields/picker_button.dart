import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/field_box/field_box.dart';
import 'package:terminasks/ui/shared/glyph/glyph_painter.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// A field of the form that opens a list: it shows what was chosen and `▾`.
class PickerButton extends StatelessWidget {
  /// Creates the button around [child].
  const PickerButton({
    required this.semanticLabel,
    required this.isOpen,
    required this.focusNode,
    required this.onPressed,
    required this.child,
    super.key,
  });

  static const double _height = 38;
  static const double _side = 10;

  /// The room inside the border of the box, from top to bottom.
  static double roomOf(TerminalMetrics metrics) {
    return metrics.snap(_height) - 2 * metrics.hairline;
  }

  /// What the screen reader says: the name of the field and what was chosen.
  final String semanticLabel;

  /// Whether its list is open.
  final bool isOpen;

  /// The focus of the button, which a click also gives.
  final FocusNode focusNode;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  /// What was chosen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: () {
        // A click does not give the focus by itself, as it does in a browser.
        focusNode.requestFocus();
        onPressed();
      },
      semanticLabel: semanticLabel,
      isExpanded: isOpen,
      focusNode: focusNode,
      // The box shows the focus of the keyboard itself.
      hasFocusRing: false,
      cornerRadius: TerminalCorners.control,
      builder: (_, states) => _Face(
        isFocused: states.contains(WidgetState.focused),
        isHovered: states.contains(WidgetState.hovered),
        child: child,
      ),
    );
  }
}

/// The box of the button, with what was chosen and `▾`.
class _Face extends StatelessWidget {
  const _Face({
    required this.isFocused,
    required this.isHovered,
    required this.child,
  });

  final bool isFocused;
  final bool isHovered;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    return FieldBox(
      isFocused: isFocused,
      isHovered: isHovered,
      height: PickerButton._height,
      radius: TerminalCorners.control,
      borderColor: colors.line2,
      padding: EdgeInsets.symmetric(
        horizontal: metrics.snap(PickerButton._side),
      ),
      child: Row(
        children: [
          Expanded(child: child),
          TerminalGlyph(TerminalGlyphShape.expand, color: colors.fg3),
        ],
      ),
    );
  }
}
