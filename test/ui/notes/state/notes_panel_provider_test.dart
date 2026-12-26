import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_state.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/sound/recorded_sounds.dart';
import '../../../support/tasks/sample_task.dart';

const NotesPrompt _prompt = AskingAboutNote('n1');

void main() {
  late ProviderContainer container;
  late NotesPanelNotifier panel;
  late RecordedSounds sounds;
  NotesPanelState state() => container.read(notesPanelProvider);

  setUp(() {
    sounds = RecordedSounds();
    container = ProviderContainer.test(
      overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
    );
    panel = container.read(notesPanelProvider.notifier);
  });

  test('it starts closed, on the list, with every folder open', () {
    expect(state().isOpen, isFalse);
    expect(state().noteId, isNull);
    expect(state().foldedFolders, isEmpty);
    expect(state().prompt, isNull);
  });

  test('it opens with what it had when it closed, but for what waited for an '
      'answer', () {
    panel
      ..openNote('n1')
      ..toggleFolder('f1')
      ..ask(_prompt)
      ..close();
    expect(state().isOpen, isFalse);

    panel.open();

    expect(state().isOpen, isTrue);
    expect(state().noteId, 'n1');
    expect(state().foldedFolders, {'f1'});
    expect(state().prompt, isNull);
  });

  test('opening it when it is open does nothing', () {
    panel
      ..open()
      ..ask(_prompt);
    container
        .read(openLayerProvider.notifier)
        .open(DeleteQuestionLayer(sampleTask()));
    final before = state();

    panel.open();

    expect(state(), same(before));
    expect(container.read(openLayerProvider), isA<DeleteQuestionLayer>());
  });

  test('the same button opens and closes it', () {
    panel.toggle();
    expect(state().isOpen, isTrue);

    panel.toggle();
    expect(state().isOpen, isFalse);
  });

  test('a note opens the panel too, and takes away what waited for an '
      'answer', () {
    panel.openNote('n1');
    expect(state().isOpen, isTrue);
    expect(state().noteId, 'n1');

    panel
      ..toggleFolder('f1')
      ..ask(_prompt)
      ..openNote('n2');
    expect(state().noteId, 'n2');
    expect(state().foldedFolders, {'f1'});
    expect(state().prompt, isNull);
  });

  test('each time a note is asked for counts, also for the one that is open, '
      'and nothing else does', () {
    expect(state().openings, 0);

    panel
      ..openNote('n1')
      ..openNote('n1');
    expect(state().openings, 2);

    panel
      ..toggleFolder('f1')
      ..ask(_prompt)
      ..back()
      ..close()
      ..open();
    expect(state().openings, 2);
  });

  test('back goes from the note to the list, and stays open', () {
    panel
      ..openNote('n1')
      ..toggleFolder('f1')
      ..ask(_prompt)
      ..back();

    expect(state().isOpen, isTrue);
    expect(state().noteId, isNull);
    expect(state().foldedFolders, {'f1'});
    expect(state().prompt, isNull);
  });

  test('a folder folds and unfolds, and the rest stays as it is', () {
    panel
      ..openNote('n1')
      ..ask(_prompt)
      ..toggleFolder('f1')
      ..toggleFolder('f2');
    expect(state().foldedFolders, {'f1', 'f2'});
    expect(state().isOpen, isTrue);
    expect(state().noteId, 'n1');
    expect(state().prompt, _prompt);

    panel.toggleFolder('f1');
    expect(state().foldedFolders, {'f2'});

    panel
      ..unfold('f1')
      ..unfold('f2');
    expect(state().foldedFolders, isEmpty);
    expect(state().prompt, _prompt);
  });

  test('one thing at a time waits for an answer', () {
    panel
      ..openNote('n1')
      ..toggleFolder('f1')
      ..ask(_prompt)
      ..ask(const NamingFolder());
    expect(state().prompt, const NamingFolder());
    expect(state().isOpen, isTrue);
    expect(state().noteId, 'n1');
    expect(state().foldedFolders, {'f1'});

    panel.ask(null);
    expect(state().prompt, isNull);
  });

  for (final (name, open) in [
    ('the panel', (NotesPanelNotifier panel) => panel.open()),
    ('a note', (NotesPanelNotifier panel) => panel.openNote('n1')),
  ]) {
    test('opening $name closes the question of whether to delete a task, and '
        'no other layer, without the sound of who gives up', () {
      final layers = container.read(openLayerProvider.notifier)
        ..open(DeleteQuestionLayer(sampleTask()));

      open(panel);
      expect(container.read(openLayerProvider), isNull);
      expect(sounds.asked, isNot(contains(AppSound.close)));

      panel.close();
      layers.open(const MonthCalendarLayer());
      open(panel);
      expect(container.read(openLayerProvider), isA<MonthCalendarLayer>());
    });
  }
}
