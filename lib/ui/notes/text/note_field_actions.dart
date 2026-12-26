import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/lines/continue_list.dart';
import 'package:terminasks/domain/notes/lines/note_edit.dart';
import 'package:terminasks/domain/notes/lines/toggle_box.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/open_link.dart';
import 'package:terminasks/domain/notes/links/paste_in_note.dart';
import 'package:terminasks/domain/notes/links/settle_links.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/notes/text/note_typing.dart';
import 'package:terminasks/ui/shared/text_field/read_clipboard.dart';

/// What the keys do in the field of a note besides typing. Each change goes
/// through the field, as if the person had written it: it is told and can be
/// undone.
final class NoteFieldActions {
  /// Creates the actions over the text of [_controller], which is typed through
  /// [_typing] and is on the screen in [_field].
  NoteFieldActions(
    this._controller,
    this._typing,
    this._field, {
    required this._onLinkChanged,
    required this._onBoxTurned,
  });

  final NoteTextController _controller;
  final NoteTyping _typing;
  final GlobalKey<EditableTextState> _field;

  // Hears that the word of a link has another address.
  final VoidCallback _onLinkChanged;

  // Hears that a box was turned, or made.
  final VoidCallback _onBoxTurned;

  /// What takes the place of the actions of any field.
  late final Map<Type, Action<Intent>> byIntent = {
    CopySelectionTextIntent: CallbackAction<CopySelectionTextIntent>(
      onInvoke: _copy,
    ),
    PasteTextIntent: CallbackAction<PasteTextIntent>(
      onInvoke: (intent) => unawaited(_paste(intent.cause)),
    ),
    UndoTextIntent: _HistoryAction<UndoTextIntent>(_undo),
    RedoTextIntent: _HistoryAction<RedoTextIntent>(_typing.letThrough),
  };

  /// Goes on with the list in the next line, or ends it when the item has
  /// nothing. False when there is no list where the caret is: the line only
  /// breaks.
  bool goOnWithList() {
    final TextEditingValue(:text, :selection, :composing) = _controller.value;
    if (!selection.isCollapsed || !composing.isCollapsed) {
      return false;
    }
    final edit = continueList(text, selection.start);
    if (edit != null) {
      _settle(edit);
    }
    return edit != null;
  }

  /// Turns the box of the line where the caret is, or makes a box of its item.
  void turnBox() {
    final TextEditingValue(:text, :selection) = _controller.value;
    final edit = toggleAtCaret(text, selection.start);
    if (edit != null && _settle(edit)) {
      _onBoxTurned();
    }
  }

  /// Takes the address of the link number [link], from 0, back out into sight,
  /// selected to be changed.
  void editLink(int link) {
    final NoteTextController(:text, :links, :marks) = _controller;
    final found = links.elementAtOrNull(link);
    if (found == null) {
      return;
    }
    final opened = openLink(text, found, marks);
    _put(
      opened.text,
      TextSelection(baseOffset: opened.start, extentOffset: opened.end),
      SelectionChangedCause.keyboard,
    );
  }

  /// Leaves the text as [edit] says. False when it would not fit in a note.
  bool _settle(NoteEdit edit) {
    final settled = settleEdit(_controller.text, edit, _controller.marks);
    if (settled case (:final text, :final caret)) {
      _put(
        text,
        TextSelection.collapsed(offset: caret),
        SelectionChangedCause.keyboard,
      );
      return true;
    }
    return false;
  }

  void _copy(CopySelectionTextIntent intent) {
    final TextEditingValue(:text, :selection) = _controller.value;
    if (selection.isCollapsed) {
      return;
    }
    final copied = unfoldLinks(selection.textInside(text), _controller.marks);
    unawaited(Clipboard.setData(ClipboardData(text: copied)));
    if (intent.collapseSelection) {
      _put(
        text.replaceRange(selection.start, selection.end, ''),
        TextSelection.collapsed(offset: selection.start),
        intent.cause,
      );
    }
  }

  Future<void> _paste(SelectionChangedCause cause) async {
    final pasted = await readClipboard();
    // The field may have left the screen in the meantime.
    if (pasted == null || _field.currentState == null) {
      return;
    }
    final TextEditingValue(:text, :selection) = _controller.value;
    final paste = pasteInNote(
      text,
      start: selection.start,
      end: selection.end,
      pasted: pasted,
      marks: _controller.marks,
    );
    if (paste == null) {
      return;
    }
    _put(
      paste.text,
      TextSelection(baseOffset: paste.start, extentOffset: paste.end),
      cause,
    );
    if (paste.isLinkChanged) {
      _onLinkChanged();
    }
  }

  void _put(String text, TextSelection selection, SelectionChangedCause cause) {
    _typing.letThrough(
      () => _field.currentState?.userUpdateTextEditingValue(
        TextEditingValue(text: text, selection: selection),
        cause,
      ),
    );
  }

  /// Flutter only keeps what was selected when a text came, and not when it was
  /// changed.
  void _undo(VoidCallback undo) {
    final text = _controller.text;
    _typing.letThrough(undo);
    final last = _controller.lastSelection;
    if (last != null && text != _controller.text) {
      _controller.selection = last;
    }
  }
}

/// Undoes or does again as any field does, inside of [_around].
class _HistoryAction<T extends Intent> extends Action<T> {
  _HistoryAction(this._around);

  final void Function(VoidCallback go) _around;

  @override
  void invoke(T intent) => _around(() => callingAction?.invoke(intent));
}
