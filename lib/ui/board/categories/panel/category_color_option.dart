import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/shared/focus/focus_ring_painter.dart';
import 'package:terminasks/ui/shared/radio/radio_option.dart';
import 'package:terminasks/ui/shared/tag/category_ink.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// One color of a category, inside the radio group of the eight.
class CategoryColorOption extends StatefulWidget {
  /// Creates the option of [color].
  const CategoryColorOption(this.color, {required this.focusNode, super.key});

  /// How high and how wide it is.
  static const double side = 18;

  /// The color.
  final CategoryColor color;

  /// The focus of the radio button.
  final FocusNode focusNode;

  @override
  State<CategoryColorOption> createState() => _CategoryColorOptionState();
}

class _CategoryColorOptionState extends State<CategoryColorOption> {
  // The hover of RawRadio goes quiet after a click, so the mouse is followed
  // here, as in Pressable.
  bool _isHovered = false;

  String get _name => switch (widget.color) {
    CategoryColor.blue => 'azul',
    CategoryColor.cyan => 'ciano',
    CategoryColor.green => 'verde',
    CategoryColor.yellow => 'amarelo',
    CategoryColor.orange => 'laranja',
    CategoryColor.red => 'vermelho',
    CategoryColor.violet => 'violeta',
    CategoryColor.pink => 'rosa',
  };

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: TerminalTooltip(
        text: _name,
        child: RadioOption<CategoryColor>(
          value: widget.color,
          label: _name,
          focusNode: widget.focusNode,
          builder: (states) =>
              _Swatch(widget.color, states: states, isHovered: _isHovered),
        ),
      ),
    );
  }
}

/// The square of one color, with the ring of the chosen one, of the mouse and
/// of the keyboard.
class _Swatch extends StatelessWidget {
  const _Swatch(this.color, {required this.states, required this.isHovered});

  // From the square to the ring of the keyboard.
  static const double _focusGap = 4;

  final CategoryColor color;
  final Set<WidgetState> states;
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final TerminalThemeData(:colors, :metrics, :motion) = theme;
    final ring = states.contains(WidgetState.selected)
        ? colors.fg
        // Clear and not absent, so that it fades in and out.
        : colors.line2.withValues(alpha: isHovered ? 1 : 0);
    return TweenAnimationBuilder(
      tween: ColorTween(end: ring),
      duration: motion.hover,
      curve: motion.soft,
      builder: (_, shown, square) => CustomPaint(
        painter: _OuterRing(shown ?? ring),
        foregroundPainter: states.contains(WidgetState.focused)
            ? FocusRingPainter(
                theme,
                cornerRadius: TerminalCorners.control,
                gap: _focusGap,
              )
            : null,
        child: square,
      ),
      child: SizedBox.square(
        dimension: metrics.snap(CategoryColorOption.side),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: categoryInk(color, colors),
            borderRadius: BorderRadius.circular(TerminalCorners.control),
          ),
        ),
      ),
    );
  }
}

/// The ring of the chosen color and of the mouse. In today's app it is a
/// shadow, from 2 to 3.5 px of the square, whose thickness the browser does not
/// round down, as it does with an outline.
class _OuterRing extends CustomPainter {
  const _OuterRing(this.color);

  static const double _from = 2;
  static const double _to = 3.5;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final square = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(TerminalCorners.control),
    );
    canvas.drawDRRect(
      square.inflate(_to),
      square.inflate(_from),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_OuterRing oldDelegate) => color != oldDelegate.color;
}
