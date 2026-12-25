import 'package:terminasks/domain/notes/links/link_address.dart';
import 'package:terminasks/domain/notes/links/link_pattern.dart';

/// A link written in full in a text, from [start] to [end].
///
/// The word is the one that is read: for an address alone, its site.
typedef WrittenLink = ({
  int start,
  int end,
  String word,
  String address,
  bool isAlone,
});

/// The links written in full in [text], in order. One that the app does not
/// open is not a link.
Iterable<WrittenLink> writtenLinks(String text) sync* {
  for (final match in writtenLinkPattern.allMatches(text)) {
    final word = match.namedGroup('word');
    final address = match.namedGroup('address') ?? match.namedGroup('alone');
    if (address != null && isOpenable(address)) {
      yield (
        start: match.start,
        end: match.end,
        word: word ?? siteName(address),
        address: address,
        isAlone: word == null,
      );
    }
  }
}
