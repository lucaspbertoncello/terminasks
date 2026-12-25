import 'package:terminasks/domain/notes/links/link_address.dart';
import 'package:terminasks/domain/notes/links/written_link.dart';
import 'package:terminasks/domain/shared/plain_text/cut_text.dart';

/// At most [length] units of [text], as [cutText]. A link that does not fit
/// whole does not go in: the text ends before it.
String cutBeforeLink(String text, int length) {
  if (length >= text.length) {
    return text;
  }
  // Not every address is a written link: `mailto:` alone, or one with a `)`.
  if (isLinkAddress(text)) {
    return '';
  }
  for (final link in writtenLinks(text)) {
    if (link.start >= length) {
      break;
    }
    if (link.end > length) {
      return text.substring(0, link.start);
    }
  }
  return cutText(text, length);
}
