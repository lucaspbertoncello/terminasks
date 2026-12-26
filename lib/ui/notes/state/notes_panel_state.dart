import 'package:flutter/foundation.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';

/// What the panel of the notes shows.
@immutable
final class NotesPanelState {
  /// Creates the state. Without anything, the panel is closed, on the list and
  /// with every folder open.
  const NotesPanelState({
    this.isOpen = false,
    this.noteId,
    this.isNoteChosen = false,
    this.foldedFolders = const {},
    this.prompt,
    this.openings = 0,
  });

  /// Whether the panel is on the screen.
  final bool isOpen;

  /// The note that is open, or null on the list.
  final String? noteId;

  /// Whether the person chose the open note since the panel opened, and did not
  /// find it there.
  final bool isNoteChosen;

  /// The ids of the folders that hide their notes.
  final Set<String> foldedFolders;

  /// What waits for a name or an answer.
  final NotesPrompt? prompt;

  /// How many times a note was asked for, also the one that was already open:
  /// each time takes the focus to it.
  final int openings;

  /// This state with [prompt] in the place of its own; null leaves none.
  NotesPanelState withPrompt(NotesPrompt? prompt) {
    return _with(foldedFolders: foldedFolders, prompt: prompt);
  }

  /// This state with [folders] as the folded ones.
  NotesPanelState withFolded(Set<String> folders) {
    return _with(foldedFolders: folders, prompt: prompt);
  }

  NotesPanelState _with({
    required Set<String> foldedFolders,
    required NotesPrompt? prompt,
  }) {
    return NotesPanelState(
      isOpen: isOpen,
      noteId: noteId,
      isNoteChosen: isNoteChosen,
      foldedFolders: foldedFolders,
      prompt: prompt,
      openings: openings,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NotesPanelState &&
        other.isOpen == isOpen &&
        other.noteId == noteId &&
        other.isNoteChosen == isNoteChosen &&
        setEquals(other.foldedFolders, foldedFolders) &&
        other.prompt == prompt &&
        other.openings == openings;
  }

  @override
  int get hashCode => Object.hash(
    isOpen,
    noteId,
    isNoteChosen,
    Object.hashAllUnordered(foldedFolders),
    prompt,
    openings,
  );
}
