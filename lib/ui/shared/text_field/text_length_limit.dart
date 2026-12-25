import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/shared/plain_text/cut_text.dart';

/// Keeps a text within [max] letters, counted as the database and the browser
/// count them (`String.length`).
///
/// It cuts what comes in, never what was already there, and leaves no emoji in
/// half. A text that was already too long can only get shorter.
class TextLengthLimit extends TextInputFormatter {
  /// Creates a limit of [max] letters.
  const TextLengthLimit(this.max);

  /// The most letters that fit.
  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.length <= max) {
      return newValue;
    }
    final (:start, :end) = _comingIn(oldValue, newValue);
    final kept = start + text.length - end;
    final fitting = _within(text.substring(start, end), max - kept);
    return TextEditingValue(
      text: text.replaceRange(start, end, fitting),
      selection: TextSelection.collapsed(offset: start + fitting.length),
    );
  }

  /// The stretch of the new text that was not in the old one. The cursor is at
  /// its end.
  ({int start, int end}) _comingIn(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final (before, after) = (oldValue.text, newValue.text);
    final TextEditingValue(selection: replaced) = oldValue;
    final cursor = newValue.selection.isValid
        ? newValue.selection.end
        : after.length;
    var end = after.length;
    var oldEnd = before.length;
    while (end > cursor && oldEnd > 0 && after[end - 1] == before[oldEnd - 1]) {
      end--;
      oldEnd--;
    }
    // Two emojis may begin with the same half: what was selected did not stay.
    final most = min(oldEnd, replaced.isValid ? replaced.start : oldEnd);
    var start = 0;
    while (start < most && start < end && after[start] == before[start]) {
      start++;
    }
    return (start: start, end: end);
  }

  /// The beginning of [text] that fits in [room], in whole characters.
  String _within(String text, int room) {
    final cut = cutText(text, room);
    // [cutText] keeps both halves of a character, but a family or a flag is one
    // letter to the person: it comes in whole or not at all.
    final whole = CharacterRange.at(text, cut.length).stringBeforeLength;
    return text.substring(0, whole);
  }
}
