import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/links/link_place.dart';
import 'package:terminasks/ui/notes/text/field_link_recognizer.dart';
import 'package:terminasks/ui/notes/text/note_field_places.dart';
import 'package:terminasks/ui/notes/text/note_link_lights.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/shared/keys/is_command_pressed.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Hears the mouse on the links of a note that is being written. A click on an
/// arrow opens its link, as one on a word with Ctrl does, and the right button
/// asks for its menu; any other click is of the field. The link under the mouse
/// lights up, and the cursor says whether a click opens it.
class NoteFieldLinks extends StatefulWidget {
  /// Creates it around the field that [builder] draws with the lights.
  const NoteFieldLinks({
    required this.controller,
    required this.editableKey,
    required this.onOpenLink,
    required this.onLinkMenu,
    required this.builder,
    super.key,
  });

  /// The text of the note.
  final NoteTextController controller;

  /// Reaches the text on the screen.
  final GlobalKey<EditableTextState> editableKey;

  /// Opens a link of the text, by its number from the start, from 0.
  final void Function(int link) onOpenLink;

  /// Asks for the menu of a link.
  final ValueChanged<LinkPlace> onLinkMenu;

  /// Draws the field, the links as lit as it is told.
  final Widget Function(BuildContext context, NoteLinkLights lights) builder;

  @override
  State<NoteFieldLinks> createState() => _NoteFieldLinksState();
}

class _NoteFieldLinksState extends State<NoteFieldLinks>
    with SingleTickerProviderStateMixin {
  late final NoteLinkLights _lights = NoteLinkLights(this);
  ScrollPosition? _scroll;

  // In the window; null when it is not over the field.
  Offset? _mouse;

  // Whether a click where the mouse is opens a link.
  bool _opens = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_lookAgain);
    HardwareKeyboard.instance.addHandler(_hear);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll?.removeListener(_lookAgain);
    _scroll = Scrollable.maybeOf(context)?.position?..addListener(_lookAgain);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_lookAgain);
    HardwareKeyboard.instance.removeHandler(_hear);
    _scroll?.removeListener(_lookAgain);
    _lights.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: _opens ? SystemMouseCursors.click : SystemMouseCursors.text,
      onEnter: (event) => _follow(event.position),
      onHover: (event) => _follow(event.position),
      onExit: (_) => _follow(null),
      child: RawGestureDetector(
        excludeFromSemantics: true,
        gestures: {
          FieldLinkRecognizer:
              GestureRecognizerFactoryWithHandlers<FieldLinkRecognizer>(
                () => FieldLinkRecognizer(debugOwner: this),
                (recognizer) => recognizer
                  ..linkOf = _linkOf
                  ..linkAt = ((at) => _find(at)?.link)
                  ..onOpen = widget.onOpenLink
                  ..onMenu = _askMenu,
              ),
        },
        child: widget.builder(context, _lights),
      ),
    );
  }

  FoundLink? _find(Offset at) {
    final field = widget.editableKey.currentState?.renderEditable;
    return field == null
        ? null
        : NoteFieldPlaces(
            field,
            TerminalTheme.of(context),
          ).linkAt(at, widget.controller);
  }

  int? _linkOf(PointerDownEvent press) {
    final found = _find(press.position);
    final isTaken = press.buttons == kSecondaryButton || _isToOpen(found);
    return isTaken ? found?.link : null;
  }

  static bool _isToOpen(FoundLink? found) =>
      found != null && (found.isArrow || isCommandPressed());

  void _askMenu(int link, Offset at) {
    final address = widget.controller.links[link].address;
    widget.onLinkMenu((link: link, address: address, at: at));
  }

  void _follow(Offset? mouse) {
    _mouse = mouse;
    _look();
  }

  // The key goes on to who has the focus.
  bool _hear(KeyEvent event) {
    _look();
    return false;
  }

  /// The text moved under a mouse that is still. Where it is now is known only
  /// once it is laid out.
  void _lookAgain() {
    if (_mouse != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _look());
    }
  }

  void _look() {
    if (!mounted) {
      return;
    }
    final mouse = _mouse;
    final found = mouse == null ? null : _find(mouse);
    final motion = TerminalTheme.of(context).motion;
    _lights.light(found?.link, duration: motion.option, curve: motion.soft);
    final opens = _isToOpen(found);
    if (opens != _opens) {
      setState(() => _opens = opens);
    }
  }
}
