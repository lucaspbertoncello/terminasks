import 'package:terminasks/domain/notes/links/link_marks.dart';

/// [text] with an arrow in the place of each mark that stands for an address,
/// as the screen and the oracle files show it.
String shownArrows(String text, LinkMarks marks) => [
  for (final character in text.split(''))
    marks.addressOf(character) == null ? character : '↗',
].join();

/// The addresses that the marks of [text] stand for, in order.
List<String> addressesIn(String text, LinkMarks marks) => [
  for (final character in text.split('')) ?marks.addressOf(character),
];
