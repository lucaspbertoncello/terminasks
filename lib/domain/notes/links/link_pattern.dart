/// The first character that may be a mark: the first one of private use.
const int firstMark = 0xE000;

/// The last character that may be a mark: the last one of private use.
const int lastMark = 0xF8FF;

/// The characters that may be a mark, as they go inside the `[]` of an
/// expression.
const String markCharacters = r'\uE000-\uF8FF';

const String _scheme = r'(?:https?://|mailto:)';

// `[word](address)`, then an address with nothing around it.
const String _written =
    '\\[(?<word>[^\\]\\n$markCharacters]+)\\]'
    '\\((?<address>[^)\\s$markCharacters]+)\\)'
    '|(?<alone>https?://[^\\s<>"\')\\]$markCharacters]+)';

/// A character that may be a mark, whether it stands for an address or not.
final RegExp markPattern = RegExp('[$markCharacters]');

/// How an address that the app opens begins.
final RegExp schemePattern = RegExp(_scheme, caseSensitive: false);

/// A text that is one address, and nothing else.
final RegExp addressPattern = RegExp(
  '^$_scheme[^\\s<>"\'$markCharacters]+\$',
  caseSensitive: false,
);

/// A link written in full: its `word` and its `address`, or the address
/// `alone`.
final RegExp writtenLinkPattern = RegExp(_written);

/// What a line of the field has besides text: a link put away, by its `kept`
/// word and its `mark`; one written in full, as in [writtenLinkPattern]; or a
/// mark away from its word.
final RegExp fieldLinkPattern = RegExp(
  '\\[(?<kept>[^\\]\\n$markCharacters]*)\\](?<mark>[$markCharacters])'
  '|$_written|[$markCharacters]',
);
