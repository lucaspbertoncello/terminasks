import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/link_pattern.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';
import 'package:terminasks/domain/notes/links/put_links_away.dart';
import 'package:terminasks/domain/notes/links/written_link.dart';

/// [body] with every finished link put away, in order, but the ones that would
/// make it pass [limit].
String foldLinks(String body, LinkMarks marks, {int limit = maxNoteLength}) =>
    putLinksAway(body, writtenLinks(body), marks, caret: 0, limit: limit).text;

/// [text] with each address written back: what is saved, and what is copied
/// from a selection.
String unfoldLinks(String text, LinkMarks marks) =>
    text.replaceAllMapped(markPattern, (match) {
      final character = match[0] ?? '';
      final address = marks.addressOf(character);
      return address == null ? character : '($address)';
    });
