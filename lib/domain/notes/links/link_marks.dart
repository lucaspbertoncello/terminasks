import 'package:terminasks/domain/notes/links/link_pattern.dart';

/// Which address each mark of an open note stands for.
///
/// A mark is one character of private use. The table only grows: undo brings
/// old marks back.
final class LinkMarks {
  /// Creates the table of a note with [body]. The characters of private use
  /// that are already there are never given.
  LinkMarks(String body) {
    _keepAsText(body);
  }

  final Map<String, String> _marks = {};
  final Map<String, String> _addresses = {};

  /// The characters of private use that are only text.
  final Set<String> _textOnly = {};

  int _next = firstMark;

  /// The mark of [address], always the same for the same one. Null when there
  /// is none left.
  String? markOf(String address) {
    final known = _marks[address];
    if (known != null) {
      return known;
    }
    while (_textOnly.contains(String.fromCharCode(_next))) {
      _next++;
    }
    if (_next > lastMark) {
      return null;
    }
    final mark = String.fromCharCode(_next++);
    _marks[address] = mark;
    _addresses[mark] = address;
    return mark;
  }

  /// The address that [character] stands for. Null: it is a character like any
  /// other.
  String? addressOf(String character) => _addresses[character];

  /// [inserted], which comes from outside the note, without the marks that
  /// stand for an address here. The others stay, and are never given.
  String cleaned(String inserted) {
    final text = inserted.replaceAllMapped(markPattern, (match) {
      final character = match[0] ?? '';
      return _addresses.containsKey(character) ? '' : character;
    });
    _keepAsText(text);
    return text;
  }

  void _keepAsText(String text) {
    for (final match in markPattern.allMatches(text)) {
      _textOnly.add(match[0] ?? '');
    }
  }
}
