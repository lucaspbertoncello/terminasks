/// What a part of a line is, which gives its look.
enum NotePartKind {
  /// A common text.
  plain,

  /// The mark that the line begins with, as `$` or `[ ]`.
  lineMark,

  /// What is around the word and the address of a link, in the field.
  bracket,

  /// The word of a link, or an address written alone.
  link,

  /// The mark that an address put away left in the text. The screen draws `↗`.
  arrow,
}

/// A stretch of a line that is drawn in one way.
final class NotePart {
  /// Creates the part.
  const NotePart(this.text, this.kind, {this.address});

  /// The characters of the line that it takes.
  final String text;

  /// What it is.
  final NotePartKind kind;

  /// The address that it opens. Null when it opens nothing.
  final String? address;

  @override
  bool operator ==(Object other) =>
      other is NotePart &&
      other.text == text &&
      other.kind == kind &&
      other.address == address;

  @override
  int get hashCode => Object.hash(text, kind, address);

  @override
  String toString() => 'NotePart($text, ${kind.name}, $address)';
}
