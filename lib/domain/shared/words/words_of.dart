final RegExp _spaces = RegExp(r'\s+');

/// The words of [text], with none of the spaces between and around them.
List<String> wordsOf(String text) {
  return text.split(_spaces).where((word) => word.isNotEmpty).toList();
}
