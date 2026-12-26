import 'package:flutter/services.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/type_in_note.dart';
import 'package:terminasks/ui/shared/text_field/text_change.dart';

/// Takes everything that is typed in a note: what does not fit is cut, and an
/// address that the caret leaves is put away. When nothing of it fits, what was
/// there stays.
///
/// A letter that is still being composed goes through as it is. Once it is
/// done, all that came since it began is taken at once. Flutter does not come
/// here when it ends because the caret or the focus went away: who has the
/// field calls [finish] then, before anything else is typed.
class NoteTyping extends TextInputFormatter {
  /// Creates it for a note whose addresses are behind [marks].
  NoteTyping(this.marks);

  /// The address behind each mark of the note.
  final LinkMarks marks;

  bool _isLetting = false;

  // What there was before the letter that is being composed, and with it.
  ({TextEditingValue before, TextEditingValue composed})? _composition;

  /// Whether there is a letter being composed that was not taken yet.
  bool get isComposing => _composition != null;

  /// Does [change], which brings a text that is already settled, without
  /// touching what it brings.
  T letThrough<T>(T Function() change) {
    _isLetting = true;
    _composition = null;
    try {
      return change();
    } finally {
      _isLetting = false;
    }
  }

  /// What [value] is once nothing in it is being composed. Its caret may already
  /// be away from the letter that was, and stays where it went.
  TextEditingValue finish(TextEditingValue value) {
    final composition = _composition;
    if (composition == null) {
      return value;
    }
    _composition = null;
    final (:before, :composed) = composition;
    final ended = _settle(before, composed);
    if (ended.text == value.text) {
      return value.copyWith(composing: TextRange.empty);
    }
    final (:start, :end, :inserted) = textChange(composed, ended);
    int moved(int offset) => switch (offset) {
      _ when offset <= start => offset,
      _ when offset >= end => offset + ended.text.length - composed.text.length,
      _ => start + inserted.length,
    };
    final TextSelection(:baseOffset, :extentOffset) = value.selection;
    return TextEditingValue(
      text: ended.text,
      selection: TextSelection(
        baseOffset: moved(baseOffset),
        extentOffset: moved(extentOffset),
      ),
    );
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_isLetting) {
      return newValue;
    }
    final before = _composition?.before ?? oldValue;
    if (newValue.composing.isCollapsed) {
      _composition = null;
      return _settle(before, newValue);
    }
    _composition = (before: before, composed: newValue);
    return newValue;
  }

  TextEditingValue _settle(TextEditingValue before, TextEditingValue after) {
    if (before.text == after.text) {
      return after;
    }
    final (:start, :end, :inserted) = textChange(before, after);
    final edit = typeInNote(
      before.text,
      start: start,
      end: end,
      inserted: inserted,
      marks: marks,
    );
    if (edit == null) {
      return before;
    }
    final (:text, :caret) = edit;
    return text == after.text
        ? after
        : TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: caret),
          );
  }
}
