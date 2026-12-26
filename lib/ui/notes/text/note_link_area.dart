import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/text/note_link_painter.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/text_areas/area_pieces.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A link of a note, under its letters. A click also gives it the focus.
class NoteLinkArea extends StatefulWidget {
  /// Creates the link on [pieces], that says [word].
  const NoteLinkArea({
    required this.pieces,
    required this.word,
    required this.underline,
    required this.onOpen,
    super.key,
  });

  /// Where it is, from the corner of the line.
  final ValueListenable<List<Rect>> pieces;

  /// What is written, which is all that the screen reader says.
  final String word;

  /// Where the line under the letters is, from the top of the line of the text.
  final double underline;

  /// Opens it.
  final VoidCallback onOpen;

  @override
  State<NoteLinkArea> createState() => _NoteLinkAreaState();
}

class _NoteLinkAreaState extends State<NoteLinkArea> {
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return Pressable(
      onPressed: _open,
      semanticLabel: widget.word,
      isLink: true,
      isInside: (local) => isOnPieces(widget.pieces.value, local),
      focusNode: _focus,
      // Around each piece, and not around all of them.
      hasFocusRing: false,
      builder: (_, states) => TweenAnimationBuilder(
        tween: Tween<double>(end: states.contains(WidgetState.hovered) ? 1 : 0),
        duration: theme.motion.hover,
        curve: theme.motion.soft,
        builder: (_, light, _) => CustomPaint(
          painter: NoteLinkPainter(
            theme,
            pieces: widget.pieces,
            underline: widget.underline,
            light: light,
            hasRing: states.contains(WidgetState.focused),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }

  void _open() {
    _focus.requestFocus();
    widget.onOpen();
  }
}
