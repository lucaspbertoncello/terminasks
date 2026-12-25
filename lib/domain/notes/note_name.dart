import 'package:terminasks/domain/shared/plain_text/cut_text.dart';

/// The title of a note that was given none.
const String untitledNote = 'sem título';

/// The name of a folder that was given none.
const String unnamedFolder = 'pasta';

/// The most that the `length` of a title or of the name of a folder may be.
const int maxNoteNameLength = 60;

final RegExp _spaces = RegExp(r'\s+');

// Not `trim`, which also takes a character that is no space to the browser.
final RegExp _spaceAtAnEnd = RegExp(r'^ | $');

/// [text] in one line, without spaces to spare, cut to the limit; [whenEmpty]
/// when nothing is left.
String cleanNoteName(String text, {required String whenEmpty}) {
  final oneLine = _withoutEnds(text.replaceAll(_spaces, ' '));
  // The cut may leave a space at the end.
  final name = _withoutEnds(cutText(oneLine, maxNoteNameLength));
  return name.isEmpty ? whenEmpty : name;
}

String _withoutEnds(String text) => text.replaceAll(_spaceAtAnEnd, '');
