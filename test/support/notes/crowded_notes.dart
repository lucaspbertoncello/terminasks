import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';

/// The boxes of [crowdedText].
const int crowdedBoxes = 300;

/// The links of [crowdedText], each one in the line of a box.
const int crowdedLinks = 200;

/// The last line of [crowdedText].
const String crowdedEnd = 'fim';

/// How many letters a test may still write after [crowdedText].
const int crowdedRoomLeft = 50;

const int _notes = 500;
const int _folders = 40;

final DateTime _aDay = DateTime(2026, 12, 20, 9);

/// Many more notes than a person has: 500 in 40 folders, 12 or 13 in each. The
/// first is `note0`, in `folder0`.
NoteBook crowdedBook() {
  return NoteBook(
    folders: [
      for (var folder = 0; folder < _folders; folder++)
        NoteFolder(
          id: 'folder$folder',
          name: 'pasta ${'$folder'.padLeft(2, '0')}',
          createdAt: _aDay,
        ),
    ],
    notes: [
      for (var note = 0; note < _notes; note++)
        Note(
          id: 'note$note',
          title: 'nota ${'$note'.padLeft(3, '0')}',
          folderId: 'folder${note % _folders}',
          createdAt: _aDay,
          changedAt: _aDay,
        ),
    ],
  );
}

/// The text of a note as long as a note may be, but for [crowdedRoomLeft],
/// with a box in every line but the last.
String crowdedText() {
  const length = maxNoteLength - crowdedRoomLeft - crowdedEnd.length;
  const perLine = length ~/ crowdedBoxes;
  // What the division leaves: the first lines have one letter more.
  const longer = length % crowdedBoxes;
  final lines = [
    for (var line = 0; line < crowdedBoxes; line++)
      line < crowdedLinks
          ? '[ ] item [link $line](https://example.com/$line)'
          : '[ ] item $line',
  ];
  return [
    // Each line has its break.
    for (final (index, line) in lines.indexed)
      '$line${' ab' * perLine}'.substring(
        0,
        index < longer ? perLine : perLine - 1,
      ),
    crowdedEnd,
  ].join('\n');
}
