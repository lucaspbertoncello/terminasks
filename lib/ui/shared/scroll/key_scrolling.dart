import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/keys/is_on_button.dart';
import 'package:terminasks/ui/shared/keys/is_writing.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';
import 'package:terminasks/ui/shared/scroll/is_scroll_key.dart';
import 'package:terminasks/ui/shared/scroll/scroll_keys.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Scrolls a box with the keys that nobody in it took, while the focus is in it,
/// as the browser does: those of [ScrollKeys], with Space.
///
/// Every key is of a text field that has the focus, and Space, of a button.
class KeyScrolling extends StatefulWidget {
  /// Creates the keys around what [builder] draws.
  const KeyScrolling({required this.builder, super.key});

  /// Draws the box, with what the controller it is given scrolls.
  final Widget Function(ScrollController controller) builder;

  @override
  State<KeyScrolling> createState() => _KeyScrollingState();
}

class _KeyScrollingState extends State<KeyScrolling> {
  final ScrollController _controller = ScrollController();
  late final ScrollKeys _scroll = ScrollKeys(_controller);

  // The last key that was pressed here to scroll. The repeats of another one
  // are of who heard it first: a button that gave the focus to the box.
  LogicalKeyboardKey? _held;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Actions(
      // Flutter scrolls with Page Up and Page Down, by steps of its own: also
      // with the repeats that are not of the box.
      actions: {ScrollIntent: DoNothingAction()},
      child: HearKeys(onKey: _hear, child: widget.builder(_controller)),
    );
  }

  KeyEventResult _hear(KeyEvent event) {
    final key = event.logicalKey;
    if (event is KeyDownEvent) {
      _held = _scrolls(event) ? key : null;
    }
    final isUsed =
        key == _held &&
        _scroll.handle(
          event,
          motion: TerminalTheme.of(context).motion,
          isShift: HardwareKeyboard.instance.isShiftPressed,
          takesSpace: true,
        );
    return isUsed ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  static bool _scrolls(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.space) {
      return isScrollKey(event);
    }
    final pressed = HardwareKeyboard.instance.logicalKeysPressed;
    return !hasCommandKey(pressed) && !isWriting() && !isOnButton();
  }
}
