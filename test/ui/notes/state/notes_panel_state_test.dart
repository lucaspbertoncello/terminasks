import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_state.dart';

// Not constant: two equal constants are the same object.
NotesPanelState _state({
  bool isOpen = true,
  String? noteId = 'n1',
  bool isNoteChosen = false,
  String folded = 'f1',
  NotesPrompt? prompt,
  int openings = 1,
}) {
  return NotesPanelState(
    isOpen: isOpen,
    noteId: noteId,
    isNoteChosen: isNoteChosen,
    foldedFolders: {folded},
    prompt: prompt ?? AskingAboutNote(folded),
    openings: openings,
  );
}

void main() {
  test('two states with the same in them are equal', () {
    expect(_state(), _state());
    expect(_state().hashCode, _state().hashCode);
  });

  test('a state is not the one that differs in anything', () {
    for (final other in [
      _state(isOpen: false),
      _state(noteId: null),
      _state(isNoteChosen: true),
      _state(folded: 'f2', prompt: const AskingAboutNote('f1')),
      _state(prompt: const AskingAboutNote('n2')),
      _state(openings: 2),
    ]) {
      expect(other, isNot(_state()));
    }
  });

  test('with another prompt, or none, everything else stays', () {
    final state = _state(isNoteChosen: true);

    for (final prompt in [const AskingAboutNote('n2'), null]) {
      expect(
        state.withPrompt(prompt),
        NotesPanelState(
          isOpen: true,
          noteId: 'n1',
          isNoteChosen: true,
          foldedFolders: const {'f1'},
          prompt: prompt,
          openings: 1,
        ),
      );
    }
  });

  test('with other folded folders, everything else stays', () {
    final state = _state(isNoteChosen: true);

    expect(
      state.withFolded(const {'f2', 'f3'}),
      const NotesPanelState(
        isOpen: true,
        noteId: 'n1',
        isNoteChosen: true,
        foldedFolders: {'f2', 'f3'},
        prompt: AskingAboutNote('f1'),
        openings: 1,
      ),
    );
  });

  test('a prompt is equal to another of its kind about the same thing', () {
    List<NotesPrompt> prompts(String id) => [
      NamingFolder(id: id),
      AskingAboutNote(id),
      AskingAboutFolder(id),
    ];

    expect(prompts('a'), prompts('a'));
    expect(
      [for (final prompt in prompts('a')) prompt.hashCode],
      [for (final prompt in prompts('a')) prompt.hashCode],
    );
    expect({...prompts('a'), ...prompts('b')}, hasLength(6));
  });
}
