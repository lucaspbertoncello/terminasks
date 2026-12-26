import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/text/note_field_actions.dart';
import 'package:terminasks/ui/notes/text/note_field_keys.dart';
import 'package:terminasks/ui/notes/text/note_field_text.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/notes/text/note_typing.dart';
import 'package:terminasks/ui/notes/text/note_void_area.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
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

  @override
  ConsumerState<NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends ConsumerState<NoteField> {
  static const Duration _linkChangedTime = Duration(milliseconds: 1400);

  final GlobalKey<EditableTextState> _field = GlobalKey();
  late final NoteTyping _typing = NoteTyping(widget.controller.marks);
  late final NoteFieldActions _actions = NoteFieldActions(
    widget.controller,
    _typing,
    _field,
    onLinkChanged: _tellLinkChanged,
  );
  late final NoteFieldKeys _keys = NoteFieldKeys(
    _actions,
    _field,
    onEscape: _escape,
  );

  bool _hadFocus = false;

  // Whether it was another window that took the keyboard.
  bool _isWindowLeft = false;

  @override
  void initState() {
    super.initState();
    _hadFocus = widget.focusNode.hasFocus;
    widget.focusNode.addListener(_followFocus);
    widget.controller.addListener(_followText);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_followFocus);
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
          child: MouseRegion(
            cursor: SystemMouseCursors.text,
            child: NoteVoidArea(
              controller: widget.controller,
              focusNode: widget.focusNode,
              editableKey: _field,
              child: Align(
                alignment: Alignment.topCenter,
                child: NoteFieldText(
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  editableKey: _field,
                  typing: _typing,
                  onChanged: widget.onChanged,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _escape() {
    _finishTyping();
    widget.onLeave();
  }

  void _followFocus() {
    final hadFocus = _hadFocus;
    _hadFocus = widget.focusNode.hasFocus;
    if (_hadFocus) {
      _stayInPlace();
      return;
    }
    if (!hadFocus) {
      return;
    }
    _finishTyping();
    // While another window has the keyboard the root holds the focus, to give
    // it back.
    final FocusManager(:primaryFocus, :rootScope) = FocusManager.instance;
    if (primaryFocus == rootScope) {
      _isWindowLeft = true;
    } else {
      widget.onLeave();
    }
  }

  /// Coming back from another window does not scroll: the note stays where it
  /// is now, as the wheel turns it also without the keyboard. Flutter goes to
  /// the caret whenever the focus comes: it asks for it right after this, to
  /// begin once the frame is done, and there it is stopped.
  void _stayInPlace() {
    if (!_isWindowLeft) {
      return;
    }
    _isWindowLeft = false;
    final place = Scrollable.maybeOf(context)?.position.pixels;
    if (place == null) {
      return;
    }
    scheduleMicrotask(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Scrollable.maybeOf(context)?.position.jumpTo(place);
        }
      });
    });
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
  }
}
