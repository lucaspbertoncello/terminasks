import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/text/note_box_painter.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/text_areas/area_pieces.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The box of a line of a note, under its letters: all of an open line, and only
/// the `[x]` of a done one. A click also gives it the focus, which stays on it as
/// it turns.
class NoteBoxArea extends StatefulWidget {
  /// Creates the box on [pieces].
  const NoteBoxArea({
    required this.pieces,
    required this.isDone,
    required this.onToggle,
    required this.onHover,
    super.key,
  });

  /// Where it is, from the corner of the line.
  final ValueListenable<List<Rect>> pieces;

  /// Whether it is checked.
  final bool isDone;

  /// Turns it.
  final VoidCallback onToggle;

  /// Called as the mouse comes over it and as it goes, with whether it is there.
  final ValueChanged<bool> onHover;

  @override
  State<NoteBoxArea> createState() => _NoteBoxAreaState();
}

class _NoteBoxAreaState extends State<NoteBoxArea> {
  static const String _check = 'Marcar';
  static const String _uncheck = 'Desmarcar';

  // The ones of the app, heard before the reading around it: there, Space
  // scrolls.
  static const Map<ShortcutActivator, Intent> _keys = {
    SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
  };

  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return Shortcuts(
      shortcuts: _keys,
      child: MouseRegion(
        opaque: false,
        onEnter: (_) => widget.onHover(true),
        onExit: (_) => widget.onHover(false),
        child: Pressable(
          onPressed: _toggle,
          semanticLabel: widget.isDone ? _uncheck : _check,
          isToggled: widget.isDone,
          isInside: (local) => isOnPieces(widget.pieces.value, local),
          focusNode: _focus,
          builder: (_, states) => TweenAnimationBuilder(
            tween: Tween<double>(
              end: states.contains(WidgetState.hovered) ? 1 : 0,
            ),
            duration: theme.motion.option,
            curve: theme.motion.soft,
            builder: (_, light, _) => CustomPaint(
              painter: NoteBoxPainter(
                pieces: widget.pieces,
                ground: fadeColor(theme.colors.bg3, light),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }

  void _toggle() {
    _focus.requestFocus();
    widget.onToggle();
  }
}
