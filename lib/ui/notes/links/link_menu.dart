import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/links/link_destination.dart';
import 'package:terminasks/ui/notes/links/link_menu_line.dart';
import 'package:terminasks/ui/shared/focus/walk_focus.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What can be done with a link of a note, under where it goes: the inside of a
/// popover with no padding.
///
/// It takes the focus as it appears. The arrows walk the lines and go around,
/// and each line has a letter of its own. It asks to be closed and leaves the
/// focus to who uses it.
class LinkMenu extends StatefulWidget {
  /// Creates the menu of the link that goes to [address].
  const LinkMenu({
    required this.address,
    required this.onOpen,
    required this.onCopy,
    required this.onEdit,
    required this.onClose,
    super.key,
  });

  /// The least it is wide, with the border around it.
  static const double minWidth = 220;

  /// Where the link goes.
  final String address;

  /// Opens the link.
  final VoidCallback onOpen;

  /// Copies the address.
  final VoidCallback onCopy;

  /// Goes to change the address.
  final VoidCallback onEdit;

  /// Hears Tab, which closes the menu. Esc is of the popover around it.
  final VoidCallback onClose;

  @override
  State<LinkMenu> createState() => _LinkMenuState();
}

class _LinkMenuState extends State<LinkMenu> {
  static const String _name = 'Link';

  // With the border around it.
  static const double _maxWidth = 320;
  static const double _padding = 4;

  final FocusNode _open = FocusNode();
  final FocusNode _copy = FocusNode();
  final FocusNode _edit = FocusNode();

  @override
  void initState() {
    super.initState();
    // The focus arrives when the line is on the screen.
    _open.requestFocus();
  }

  @override
  void dispose() {
    _open.dispose();
    _copy.dispose();
    _edit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return HearKeys(
      onKey: _hear,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: _name,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: metrics.snap(_maxWidth) - 2 * metrics.hairline,
          ),
          child: Padding(
            padding: EdgeInsets.all(metrics.snap(_padding)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinkDestination(widget.address),
                LinkMenuLine(
                  key: const ValueKey('item:open'),
                  label: 'abrir link',
                  letter: 'a',
                  focusNode: _open,
                  onPressed: widget.onOpen,
                ),
                LinkMenuLine(
                  key: const ValueKey('item:copy'),
                  label: 'copiar link',
                  letter: 'c',
                  focusNode: _copy,
                  onPressed: widget.onCopy,
                ),
                LinkMenuLine(
                  key: const ValueKey('item:edit'),
                  label: 'editar link',
                  letter: 'e',
                  focusNode: _edit,
                  onPressed: widget.onEdit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Takes every key but the shortcuts, which are also for who is around, and
  /// the ones that press a line.
  KeyEventResult _hear(KeyEvent event) {
    final pressed = HardwareKeyboard.instance.logicalKeysPressed;
    if (event is KeyUpEvent ||
        hasCommandKey(pressed) ||
        isEnter(event) ||
        event.logicalKey == LogicalKeyboardKey.space) {
      return KeyEventResult.ignored;
    }
    final isWalk =
        walkFocus([_open, _copy, _edit], event) == KeyEventResult.handled;
    // A held key is used and does nothing.
    if (!isWalk && event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.tab) {
        widget.onClose();
      } else {
        _actionOf(typedCharacter(event, pressed: pressed))?.call();
      }
    }
    return KeyEventResult.handled;
  }

  VoidCallback? _actionOf(String? letter) {
    return switch (letter?.toLowerCase()) {
      'a' => widget.onOpen,
      'c' => widget.onCopy,
      'e' => widget.onEdit,
      _ => null,
    };
  }
}
