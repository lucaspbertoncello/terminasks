import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/button/bar_button_face.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The button of the status bar that opens and closes the panel of the notes,
/// with a mark when there is a note.
class NotesButton extends StatelessWidget {
  /// Creates the button.
  const NotesButton({
    required this.isOpen,
    required this.hasNotes,
    required this.onPressed,
    super.key,
  });

  static const String _label = 'notas';
  static const String _tooltip = 'Notas (b)';

  /// Whether the panel is open.
  final bool isOpen;

  /// Whether there is some note, which the mark tells.
  final bool hasNotes;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TerminalTooltip(
      text: _tooltip,
      child: Pressable(
        key: const ValueKey('notesButton'),
        onPressed: onPressed,
        semanticLabel: _label,
        isToggled: isOpen,
        cornerRadius: TerminalCorners.block,
        builder: (_, states) => BarButtonFace(
          name: _label,
          nameKey: const ValueKey('name'),
          isLit: isOpen || states.contains(WidgetState.hovered),
          after: [if (hasNotes) const _Mark()],
        ),
      ),
    );
  }
}

/// The small square that tells that there is a note.
class _Mark extends StatelessWidget {
  const _Mark();

  static const double _size = 5;
  static const double _gap = 6;
  static const double _radius = 1;

  // How much higher it starts than the letters stand in their own line: as that
  // line is 2 px down in the button, it ends 2 px above their row.
  static const double _rise = 5;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final typography = theme.typography;
    return Padding(
      padding: EdgeInsets.only(
        left: metrics.snap(_gap),
        top: metrics.snap(typography.rowOf(typography.small) - _rise),
      ),
      child: SizedBox.square(
        key: const ValueKey('mark'),
        dimension: metrics.snap(_size),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.accent,
            borderRadius: BorderRadius.circular(_radius),
          ),
        ),
      ),
    );
  }
}
