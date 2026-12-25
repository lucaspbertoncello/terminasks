import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/continue_list.dart';
import 'package:terminasks/domain/notes/lines/note_edit.dart';
import 'package:terminasks/domain/notes/lines/toggle_box.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/paste_in_note.dart';
import 'package:terminasks/domain/notes/links/settle_links.dart';
import 'package:terminasks/domain/notes/links/type_in_note.dart';

import '../../../support/notes/shown_arrows.dart';
import '../../../support/oracle/oracle_notes.dart';

void main() {
  for (final isByLetter in const [true, false]) {
    final how = isByLetter ? 'letter by letter' : 'all at once';
    for (final (:name, :body, :select, :steps) in oracleEditingCases()) {
      test('$name, typed $how', () {
        final note = _WrittenNote(body, select, isByLetter: isByLetter);
        for (final step in steps) {
          note.run(step);

          expect(shownArrows(note.text, note.marks), step.shown);
          expect(note.selection, step.selection);
          expect(unfoldLinks(note.text, note.marks), step.body);
          expect(note.copied, step.copied);
          expect(note.isLinkChanged, step.message == 'link trocado');
        }
      });
    }
  }
}

/// A note in a field with no screen: the rules, and the texts to undo.
class _WrittenNote {
  _WrittenNote(String body, this.selection, {required this.isByLetter})
    : marks = LinkMarks(body) {
    text = foldLinks(body, marks);
    _kept.add(text);
  }

  final LinkMarks marks;
  final bool isByLetter;
  late String text;
  EditingSelection selection;

  /// What the last step sent to the clipboard.
  String? copied;

  /// Whether the last step gave another address to a link.
  bool isLinkChanged = false;

  final List<String> _kept = [];
  int _at = 0;
  String _clipboard = '';

  void run(EditingStep step) {
    copied = null;
    isLinkChanged = false;
    final value = step.value ?? '';
    switch (step.step) {
      case 'type':
        (isByLetter ? value.split('') : [value]).forEach(_type);
      case 'paste':
        _paste(value);
      case 'pasteBack':
        _paste(_clipboard);
      case 'backspace':
        _erase();
      case 'copy':
        _copy();
      case 'cut':
        _copy();
        _type('');
      case 'end':
        selection = (start: text.length, end: text.length);
      case 'enter':
        final edit = continueList(text, selection.start);
        edit == null ? _type('\n') : _put(settleEdit(text, edit, marks));
      case 'ctrlEnter':
        final edit = toggleAtCaret(text, selection.start);
        _put(edit == null ? null : settleEdit(text, edit, marks));
      case 'undo':
        return _goTo(_at - 1, step.selection);
      case 'redo':
        return _goTo(_at + 1, step.selection);
      default:
        fail('${step.step} is no step');
    }
    _keep();
  }

  /// Keeps the text to undo, if it changed.
  void _keep() {
    if (text != _kept[_at]) {
      _kept
        ..length = _at + 1
        ..add(text);
      _at++;
    }
  }

  void _goTo(int at, EditingSelection selected) {
    _at = at;
    text = _kept[at];
    selection = selected;
  }

  void _type(String inserted) => _put(
    typeInNote(
      text,
      start: selection.start,
      end: selection.end,
      inserted: inserted,
      marks: marks,
    ),
  );

  void _erase() {
    if (selection.start == selection.end) {
      selection = (start: selection.start - 1, end: selection.end);
    }
    _type('');
  }

  void _paste(String pasted) {
    final paste = pasteInNote(
      text,
      start: selection.start,
      end: selection.end,
      pasted: pasted,
      marks: marks,
    );
    if (paste != null) {
      text = paste.text;
      selection = (start: paste.start, end: paste.end);
      isLinkChanged = paste.isLinkChanged;
    }
  }

  void _copy() {
    final part = text.substring(selection.start, selection.end);
    copied = _clipboard = unfoldLinks(part, marks);
  }

  void _put(NoteEdit? edit) {
    if (edit != null) {
      text = edit.text;
      selection = (start: edit.caret, end: edit.caret);
    }
  }
}
