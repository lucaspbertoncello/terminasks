import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/links/link_place.dart';
import 'package:terminasks/ui/notes/text/caret_reveal_gate.dart';
import 'package:terminasks/ui/notes/text/note_field_actions.dart';
import 'package:terminasks/ui/notes/text/note_field_focus.dart';
import 'package:terminasks/ui/notes/text/note_field_keys.dart';
import 'package:terminasks/ui/notes/text/note_field_links.dart';
import 'package:terminasks/ui/notes/text/note_field_text.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/notes/text/note_typing.dart';
import 'package:terminasks/ui/notes/text/note_void_area.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Where a note is written, over all the room of its text. It stays there while
/// the note is read, without being seen, to keep what can be undone.
class NoteField extends ConsumerStatefulWidget {
  /// Creates the field of the text of [controller].
  const NoteField({
    required this.controller,
    required this.focusNode,
    required this.isWriting,
    required this.onChanged,
    required this.onLeave,
    required this.onLinkMenu,
    required this.onOpenLink,
    super.key,
  });

  /// The text of the note.
  final NoteTextController controller;

  /// The focus of the field. Who has it lets it be taken only while the note is
  /// written.
  final FocusNode focusNode;

  /// Whether the field is seen.
  final bool isWriting;

  /// Called at each change that the person makes in the text.
  final VoidCallback onChanged;

  /// Called when the person leaves: with Esc, when the field still has the
  /// focus, or by taking it somewhere else.
  final VoidCallback onLeave;

  /// Asks for the menu of a link.
  final ValueChanged<LinkPlace> onLinkMenu;

  /// Opens a link of the text, by its number from the start, from 0.
  final void Function(int link) onOpenLink;

  @override
  ConsumerState<NoteField> createState() => NoteFieldState();
}

/// The field of a note, for who opens a menu over it or changes a link.
class NoteFieldState extends ConsumerState<NoteField> {
  static const Duration _linkChangedTime = Duration(milliseconds: 1400);

  final GlobalKey<EditableTextState> _field = GlobalKey();
  late final NoteTyping _typing = NoteTyping(widget.controller.marks);
  late final NoteFieldActions _actions = NoteFieldActions(
    widget.controller,
    _typing,
    _field,
    onLinkChanged: _tellLinkChanged,
    onBoxTurned: () => ref.read(playSoundProvider)(AppSound.tick),
  );
  late final NoteFieldKeys _keys = NoteFieldKeys(
    _actions,
    _field,
    onEscape: _escape,
  );

  late final NoteFieldFocus _focus;

  @override
  void initState() {
    super.initState();
    _focus = NoteFieldFocus(
      widget.focusNode,
      onLost: _finishTyping,
      onLeave: () => widget.onLeave(),
    );
    widget.controller.addListener(_followText);
  }

  @override
  void dispose() {
    _focus.dispose();
    widget.controller.removeListener(_followText);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Offstage(
      offstage: !widget.isWriting,
      child: HearKeys(
        onKey: _keys.hear,
        child: Actions(
          actions: _actions.byIntent,
          child: NoteFieldLinks(
            controller: widget.controller,
            editableKey: _field,
            onOpenLink: widget.onOpenLink,
            onLinkMenu: widget.onLinkMenu,
            builder: (_, lights) => NoteVoidArea(
              controller: widget.controller,
              focusNode: widget.focusNode,
              editableKey: _field,
              child: Align(
                alignment: Alignment.topCenter,
                child: CaretRevealGate(
                  isShut: () => _focus.isStill,
                  child: NoteFieldText(
                    controller: widget.controller,
                    focusNode: widget.focusNode,
                    editableKey: _field,
                    typing: _typing,
                    lights: lights,
                    onChanged: widget.onChanged,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// See [NoteFieldFocus.lend].
  void lendFocus() => _focus.lend();

  /// See [NoteFieldFocus.endLoan].
  void endLoan() => _focus.endLoan();

  /// Takes the address of the link number [link], from 0, back out into sight,
  /// selected to be changed.
  void editLink(int link) {
    _focus.showCaret();
    _actions.editLink(link);
  }

  void _escape() {
    _finishTyping();
    widget.onLeave();
  }

  /// A letter stops being composed also when the caret goes away from it.
  void _followText() {
    if (_typing.isComposing && widget.controller.value.composing.isCollapsed) {
      _finishTyping();
    }
  }

  /// A letter that was still being composed stays, as far as it fits.
  void _finishTyping() {
    final NoteField(:controller, :onChanged) = widget;
    final written = controller.text;
    controller.value = _typing.finish(controller.value);
    if (controller.text != written) {
      onChanged();
    }
  }

  void _tellLinkChanged() {
    ref
        .read(statusMessageProvider.notifier)
        .show(
          'link trocado',
          kind: StatusMessageKind.success,
          duration: _linkChangedTime,
        );
    ref.read(playSoundProvider)(AppSound.save);
  }
}
