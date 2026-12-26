import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/shared/plain_text/cut_text.dart';
import 'package:terminasks/ui/shared/text_field/text_change.dart';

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
    final (:start, :end, :inserted) = textChange(oldValue, newValue);
    final kept = text.length - inserted.length;
    final fitting = _within(inserted, max - kept);
    return TextEditingValue(
      text: oldValue.text.replaceRange(start, end, fitting),
      selection: TextSelection.collapsed(offset: start + fitting.length),
    );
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
