import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/list/notes_row_frame.dart';
import 'package:terminasks/ui/shared/focus/focus_ring_painter.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The button of a row, from its start up to where its small buttons begin,
/// with the focus ring inside it.
class NotesRowButton extends StatelessWidget {
  /// Creates the button that draws [child].
  const NotesRowButton({
    required this.label,
    required this.onPressed,
    required this.child,
    this.isExpanded,
    this.focusNode,
    super.key,
  });

  static const double _side = 8;

  // The ring is inside the button: its inner edge this far from the side. The
  // painter draws outward, from [_ringGap] outside of the box it is given.
  static const double _ringInside = 2;
  static const double _ringGap = 2;
  static const double _ringCorner = 1;

  /// What the screen reader says.
  final String label;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  /// Whether what it opens is open; null when it opens nothing.
  final bool? isExpanded;

  /// The focus of the button, when who uses it needs to give it.
  final FocusNode? focusNode;

  /// The row of what is in it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final side = EdgeInsets.symmetric(horizontal: metrics.snap(_side));
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      isExpanded: isExpanded,
      focusNode: focusNode,
      hasFocusRing: false,
      builder: (_, states) => SizedBox(
        height: metrics.snap(NotesRowFrame.height),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(padding: side, child: child),
            Padding(
              padding: EdgeInsets.all(
                metrics.stroke(_ringInside) + metrics.stroke(_ringGap),
              ),
              child: CustomPaint(
                foregroundPainter: states.contains(WidgetState.focused)
                    ? FocusRingPainter(
                        theme,
                        cornerRadius: _ringCorner,
                        gap: _ringGap,
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
