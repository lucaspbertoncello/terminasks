// What a browser takes for a space: not the one that keeps two words together.
final RegExp _spaces = RegExp(r'[ \t\n\r\f]+');

/// [text] as a browser shows it: line breaks and spaces in a row become a
/// single space.
String withSingleSpaces(String text) => text.replaceAll(_spaces, ' ');
