import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/shared/glyph/glyph_painter.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The button of a card that takes the task to the next column.
class MoveButton extends StatelessWidget {
  /// Creates the button that goes to the column [to].
  const MoveButton({
    required this.to,
    required this.isNarrow,
    required this.onPressed,
    super.key,
  });

  static const double _height = 28;
  static const double _padding = 12;
  static const double _narrowPadding = 9;

  /// The column where the task lands.
  final TaskStatus to;

  /// Whether it has only the arrow, as on a narrow card.
  final bool isNarrow;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    // Inside the border.
    final side = metrics.snap(isNarrow ? _narrowPadding : _padding);
    final top = _contentTop(metrics);
    final label = 'mover para ${to.label}';
    return TerminalTooltip(
      text: '$label (shift + →)',
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: label,
        cornerRadius: TerminalCorners.control,
        builder: (_, states) {
          final isHovered = states.contains(WidgetState.hovered);
          return AnimatedContainer(
            duration: motion.hover,
            curve: motion.soft,
            height: metrics.snap(_height),
            decoration: BoxDecoration(
              color: isHovered ? colors.accent : null,
              border: Border.all(
                color: isHovered ? colors.accent : colors.line2,
                width: metrics.hairline,
              ),
              borderRadius: BorderRadius.circular(TerminalCorners.control),
            ),
            child: AnimatedDefaultTextStyle(
              duration: motion.hover,
              curve: motion.soft,
              style: typography.small.copyWith(
                fontWeight: FontWeight.w600,
                color: isHovered ? colors.onAccent : colors.fg2,
              ),
              // Outside of the container, which would make it slide when the
              // card gets narrow.
              child: Padding(
                padding: EdgeInsets.only(left: side, right: side, top: top),
                child: _MoveContent(
                  name: switch (to) {
                    _ when isNarrow => null,
                    TaskStatus.done => 'concluir',
                    _ => 'iniciar',
                  },
                  isHovered: isHovered,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Where the text starts, which is in the middle of the height.
  double _contentTop(TerminalMetrics metrics) {
    final room = metrics.snap(_height) - TerminalTypography.bodyLine;
    return metrics.snap(room / 2) - metrics.hairline;
  }
}

/// The name of the button, when it has one, and the arrow.
class _MoveContent extends StatelessWidget {
  const _MoveContent({required this.name, required this.isHovered});

  static const double _gap = 8;

  // How far the arrow goes under the mouse.
  static const double _arrowWay = 3;

  final String? name;
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:metrics, :motion) = TerminalTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (name case final name?) ...[
          _MoveLine(
            key: const ValueKey('name'),
            child: WholeWidth(child: Text(name, softWrap: false)),
          ),
          SizedBox(width: metrics.snap(_gap)),
        ],
        AnimatedContainer(
          duration: motion.moveArrow,
          curve: motion.glide,
          transform: Matrix4.translationValues(
            isHovered ? metrics.snap(_arrowWay) : 0,
            0,
            0,
          ),
          child: const _MoveLine(
            key: ValueKey('arrow'),
            child: TerminalGlyph(TerminalGlyphShape.forward),
          ),
        ),
      ],
    );
  }
}

/// A part of the button, in the middle of a line that is higher than its own.
class _MoveLine extends StatelessWidget {
  const _MoveLine({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: TerminalTypography.bodyLine,
      child: Align(widthFactor: 1, child: child),
    );
  }
}
