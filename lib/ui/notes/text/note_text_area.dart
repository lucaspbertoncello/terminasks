import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/links/link_place.dart';
import 'package:terminasks/ui/notes/text/note_field.dart';
import 'package:terminasks/ui/notes/text/note_reading.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';

/// The room of the text of a note, which scrolls: the note to be read, or the
/// field where it is written, in the same place.
///
/// All of the room is of the field, the bar included: a press on it does not
/// take the focus away while the note is written.
class NoteTextArea extends StatelessWidget {
  /// Creates the room of [text], scrolled by [scroll].
  const NoteTextArea({
    required this.text,
    required this.scroll,
    required this.fieldKey,
    required this.fieldFocus,
    required this.isWriting,
    required this.onChanged,
    required this.onLeave,
    required this.onToggle,
    required this.onOpenLink,
    required this.onLinkMenu,
    required this.onEdit,
    required this.onLinkChanged,
    required this.onBoxTurned,
    super.key,
  });

  /// The text of the note, read or written.
  final NoteTextController text;

  /// How far it is scrolled, the same for both.
  final ScrollController scroll;

  /// Reaches the field.
  final GlobalKey<NoteFieldState> fieldKey;

  /// The focus of the field.
  final FocusNode fieldFocus;

  /// Whether the note is written, and not read.
  final bool isWriting;

  /// See [NoteField.onChanged].
  final VoidCallback onChanged;

  /// See [NoteField.onLeave].
  final VoidCallback onLeave;

  /// See [NoteReading.onToggle].
  final ValueChanged<int> onToggle;

  /// See [NoteReading.onOpenLink].
  final void Function(int link) onOpenLink;

  /// See [NoteReading.onLinkMenu].
  final ValueChanged<LinkPlace> onLinkMenu;

  /// See [NoteReading.onEdit].
  final void Function(int? line) onEdit;

  /// See [NoteField.onLinkChanged].
  final VoidCallback onLinkChanged;

  /// See [NoteField.onBoxTurned].
  final VoidCallback onBoxTurned;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TapRegion(
        groupId: EditableText,
        // Nothing is drawn in the room of the bar when there is no bar.
        behavior: HitTestBehavior.opaque,
        child: LayoutBuilder(
          builder: (_, room) => TerminalScrollArea(
            controller: scroll,
            keepsBarRoom: true,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: room.maxHeight),
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  NoteField(
                    key: fieldKey,
                    controller: text,
                    focusNode: fieldFocus,
                    isWriting: isWriting,
                    onChanged: onChanged,
                    onLeave: onLeave,
                    onLinkMenu: onLinkMenu,
                    onOpenLink: onOpenLink,
                    onLinkChanged: onLinkChanged,
                    onBoxTurned: onBoxTurned,
                  ),
                  if (!isWriting)
                    NoteReading(
                      body: text.body,
                      onToggle: onToggle,
                      onOpenLink: onOpenLink,
                      onLinkMenu: onLinkMenu,
                      onEdit: onEdit,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
