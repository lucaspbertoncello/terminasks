import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/text/note_link_painter.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/text_areas/area_pieces.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A link of a note, under its letters. A click also gives it the focus; the
/// right button does it too and asks for its menu, as the keys of the menus do.
class NoteLinkArea extends StatefulWidget {
  /// Creates the link on [pieces], that says [word].
  const NoteLinkArea({
    required this.pieces,
    required this.word,
    required this.onOpen,
    required this.onMenu,
    super.key,
  });

  /// Where it is, from the corner of the line.
  final ValueListenable<List<Rect>> pieces;

  /// What is written, which is all that the screen reader says.
  final String word;

  /// Opens it.
  final VoidCallback onOpen;

  /// Asks for its menu at a point of the window.
  final ValueChanged<Offset> onMenu;

  @override
  State<NoteLinkArea> createState() => _NoteLinkAreaState();
}

class _NoteLinkAreaState extends State<NoteLinkArea> {
  // From the link to a menu that a key opens.
  static const double _menuGap = 4;

  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return HearKeys(
      onKey: _hear,
      child: GestureDetector(
        excludeFromSemantics: true,
        onSecondaryTapUp: (details) {
          if (_isInside(details.localPosition)) {
            _focus.requestFocus();
            // At once: as it opens, the menu keeps who has it.
            FocusManager.instance.applyFocusChangesIfNeeded();
            widget.onMenu(details.globalPosition);
          }
        },
        child: Pressable(
          onPressed: _open,
          semanticLabel: widget.word,
          isLink: true,
          isInside: _isInside,
          focusNode: _focus,
          // Around each piece, and not around all of them.
          hasFocusRing: false,
          builder: (_, states) => TweenAnimationBuilder(
            tween: Tween<double>(
              end: states.contains(WidgetState.hovered) ? 1 : 0,
            ),
            duration: theme.motion.hover,
            curve: theme.motion.soft,
            builder: (_, light, _) => CustomPaint(
              painter: NoteLinkPainter(
                theme,
                pieces: widget.pieces,
                light: light,
                hasRing: states.contains(WidgetState.focused),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }

  bool _isInside(Offset local) => isOnPieces(widget.pieces.value, local);

  void _open() {
    _focus.requestFocus();
    widget.onOpen();
  }

  KeyEventResult _hear(KeyEvent event) {
    if (event is KeyUpEvent || !_isMenuKey(event)) {
      return KeyEventResult.ignored;
    }
    final link = context.findRenderObject();
    // A held key is used and does nothing.
    if (event is KeyDownEvent && link is RenderBox) {
      widget.onMenu(link.localToGlobal(Offset(0, link.size.height + _menuGap)));
    }
    return KeyEventResult.handled;
  }

  static bool _isMenuKey(KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    return switch (event.logicalKey) {
      LogicalKeyboardKey.contextMenu => true,
      LogicalKeyboardKey.f10 =>
        keyboard.isShiftPressed && !hasCommandKey(keyboard.logicalKeysPressed),
      _ => false,
    };
  }
}
