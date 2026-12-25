import 'package:terminasks/domain/notes/lines/note_edit.dart';
import 'package:terminasks/domain/notes/lines/note_line_head.dart';
import 'package:terminasks/domain/notes/links/cut_before_link.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/incoming_text.dart';
import 'package:terminasks/domain/notes/links/link_address.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/link_pattern.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';
import 'package:terminasks/domain/notes/links/settle_links.dart';

/// A note after something was pasted, and what is selected in it.
///
/// `isLinkChanged`: another address was given to the selected word.
typedef NotePaste = ({String text, int start, int end, bool isLinkChanged});

// Not `trim`, which also takes a character that is no space to the browser.
final RegExp _onlyWord = RegExp(r'^\s*(\S+)\s*$');

// What was written just before the caret: a `(`, also in a line above, and, in
// the line of the caret, the rest.
final RegExp _openAddress = RegExp(r'\(\s*$');
final RegExp _openWord = RegExp(r'\[[^\]]*$');
final RegExp _closedWord = RegExp('\\[[^\\]$markCharacters]+\\]\$');

final RegExp _restOfWord = RegExp(r'[^\[\n]*\]');

// What the word of a link does not have.
final RegExp _notInWord = RegExp('[\\[\\]\\n$markCharacters]');

/// Pastes [pasted] over the selection, from [start] to [end].
///
/// One address over a word, or just after `[word]`, becomes the address of it;
/// over the whole word of a link, its new address. In any other place, the
/// links that come in the text are put away. Null when nothing fits: the text
/// and the selection stay.
NotePaste? pasteInNote(
  String text, {
  required int start,
  required int end,
  required String pasted,
  required LinkMarks marks,
}) {
  final target = _Target(text, start: start, end: end, marks: marks);
  if (target.isInAddress) {
    return target.insert(pasted, isInLink: true);
  }
  final word = _onlyWord.firstMatch(pasted)?[1] ?? '';
  final address = isLinkAddress(word) ? word : null;
  if (target.isInWord) {
    return address != null && target.isWordOfLink
        ? target.changeAddress(address)
        : target.insert(pasted, isInLink: true);
  }
  if (address != null && target.isPlainWord) {
    return target.link('[${target.selected}]', address);
  }
  if (address != null && target.isAfterWord) {
    return target.link('', address);
  }
  return target.insert(pasted, isInLink: false);
}

/// The place where something is pasted, and what it does to the text.
final class _Target {
  _Target(
    this.text, {
    required this.start,
    required this.end,
    required this.marks,
  }) : before = text.substring(lineAround(text, start).start, start),
       selected = text.substring(start, end);

  final String text;
  final int start;
  final int end;
  final LinkMarks marks;

  /// The line of the selection, up to it.
  final String before;
  final String selected;

  /// After a `(` opened by hand.
  bool get isInAddress => _openAddress.hasMatch(text.substring(0, start));

  /// Between the `[` and the `]` of a word.
  bool get isInWord =>
      _openWord.hasMatch(before) &&
      _restOfWord.matchAsPrefix(text, end) != null;

  /// The selection is the whole word of a link put away.
  bool get isWordOfLink =>
      selected.isNotEmpty &&
      before.endsWith('[') &&
      text.startsWith(']', end) &&
      end + 1 < text.length &&
      marks.addressOf(text[end + 1]) != null;

  /// The selection may be the word of a link.
  bool get isPlainWord => selected.isNotEmpty && !_notInWord.hasMatch(selected);

  /// Nothing is selected, and the caret is just after `[word]`, not a box.
  bool get isAfterWord {
    final head = noteLineHead(before);
    return selected.isEmpty &&
        _closedWord.hasMatch(before) &&
        head.indent + head.markLength < before.length;
  }

  /// Gives another [address] to the link whose word is selected.
  NotePaste? changeAddress(String address) {
    final changed = text.replaceRange(end + 1, end + 2, _away(address));
    return isTooLong(changed, before: text, marks: marks)
        ? null
        : (text: changed, start: start, end: end, isLinkChanged: true);
  }

  /// Puts [word] and its [address] in the place of the selection.
  NotePaste? link(String word, String address) {
    final linked = '$word${_away(address)}';
    final changed = text.replaceRange(start, end, linked);
    return isTooLong(changed, before: text, marks: marks)
        ? null
        : _withCaret(changed, start + linked.length);
  }

  /// Puts what fits of [pasted] in the place of the selection, with its links
  /// put away, or as it came when it is in a link still being written.
  NotePaste? insert(String pasted, {required bool isInLink}) {
    final room = roomBetween(text, start: start, end: end, marks: marks);
    final fitting = cutBeforeLink(incomingText(pasted, marks), room);
    if (fitting.isEmpty) {
      return null;
    }
    final folded = isInLink ? fitting : foldLinks(fitting, marks, limit: room);
    final changed = text.replaceRange(start, end, folded);
    final caret = start + folded.length;
    if (folded != fitting) {
      return _withCaret(changed, caret);
    }
    final settled = settleLinks(changed, caret, marks);
    return _withCaret(settled.text, settled.caret);
  }

  /// The mark of [address], or, with none left, the address written.
  String _away(String address) => marks.markOf(address) ?? '($address)';

  NotePaste _withCaret(String text, int caret) =>
      (text: text, start: caret, end: caret, isLinkChanged: false);
}
