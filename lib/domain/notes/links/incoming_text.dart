import 'package:terminasks/domain/notes/links/link_marks.dart';

final RegExp _otherLineBreak = RegExp(r'\r\n?');

/// [text], typed or pasted, as a note takes it: one kind of line break, and no
/// mark that stands for an address in that note.
String incomingText(String text, LinkMarks marks) =>
    marks.cleaned(text.replaceAll(_otherLineBreak, '\n'));
