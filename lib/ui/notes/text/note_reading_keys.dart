import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/shared/keys/is_writing.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';
import 'package:terminasks/ui/shared/scroll/is_scroll_key.dart';
import 'package:terminasks/ui/shared/scroll/scroll_keys.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Takes the focus for a note that is read, and hears its keys: the ones that
/// scroll it, also with the focus on a link or on a box, and the ones that go to
/// the writing. While it is written, the keys are of the field.
class NoteReadingKeys extends StatefulWidget {
  /// Creates the keys around the reading, which is [child].
  const NoteReadingKeys({
    required this.focusNode,
    required this.controller,
    required this.isReading,
    required this.onFocus,
    required this.onEdit,
    required this.child,
    super.key,
  });

  /// The focus of the reading itself.
  final FocusNode focusNode;

  /// Who scrolls the note.
  final ScrollController controller;

  /// Whether Tab stops at the note itself: while it is written, only the field
  /// in [child] is there.
  final bool isReading;

  /// Called when the note itself gets the focus.
  final VoidCallback onFocus;

  /// Goes to the writing.
  final VoidCallback onEdit;

  /// The reading, with what scrolls it.
  final Widget child;

  @override
  State<NoteReadingKeys> createState() => _NoteReadingKeysState();
}

class _NoteReadingKeysState extends State<NoteReadingKeys> {
  static const Set<String> _editLetters = {'i', 'e'};

  late ScrollKeys _scroll = ScrollKeys(widget.controller);

  @override
  void didUpdateWidget(NoteReadingKeys oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _scroll = ScrollKeys(widget.controller);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      // As with a button: a click anywhere else takes the focus away.
      onTapOutside: (_) => widget.focusNode.unfocus(),
      child: Focus(
        focusNode: widget.focusNode,
        includeSemantics: false,
        skipTraversal: !widget.isReading,
        onFocusChange: (_) => _tellFocus(),
        onKeyEvent: _hear,
        child: widget.child,
      ),
    );
  }

  void _tellFocus() {
    if (widget.focusNode.hasPrimaryFocus) {
      widget.onFocus();
    }
  }

  KeyEventResult _hear(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || isWriting()) {
      return KeyEventResult.ignored;
    }
    if (node.hasPrimaryFocus && _isToEdit(event)) {
      // Holding the key goes there once.
      if (event is KeyDownEvent) {
        widget.onEdit();
      }
      return KeyEventResult.handled;
    }
    final keyboard = HardwareKeyboard.instance;
    final isSpace =
        event.logicalKey == LogicalKeyboardKey.space &&
        !hasCommandKey(keyboard.logicalKeysPressed);
    final isUsed =
        (isSpace || isScrollKey(event)) &&
        _scroll.handle(
          event,
          motion: TerminalTheme.of(context).motion,
          isShift: keyboard.isShiftPressed,
          takesSpace: true,
        );
    return isUsed ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  static bool _isToEdit(KeyEvent event) {
    final pressed = HardwareKeyboard.instance.logicalKeysPressed;
    return isEnter(event)
        ? !hasCommandKey(pressed)
        : _editLetters.contains(typedCharacter(event, pressed: pressed));
  }
}
