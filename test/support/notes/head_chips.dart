import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/chip/notes_chip.dart';

/// The two buttons that the head of the list of notes has, under the names they
/// have in the files of today's app.
List<Widget> headChips() => [
  for (final (name, label) in const [
    ('newNote', '+ nota'),
    ('newFolder', '+ pasta'),
  ])
    NotesChip(
      key: ValueKey(name),
      label: label,
      kind: NotesChipKind.head,
      onPressed: () {},
    ),
];
