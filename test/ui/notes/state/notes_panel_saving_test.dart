import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../../../support/notes/note_writes_scene.dart';

typedef _Step = void Function(NotesPanelNotifier panel);

final Map<String, _Step> _waysOut = {
  'going back to the list': (panel) => panel.back(),
  'opening another note': (panel) => panel.openNote('recipes'),
  'closing the panel': (panel) => panel.close(),
  'the button that closes it': (panel) => panel.toggle(),
};

final Map<String, _Step> _waysIn = {
  'the panel': (panel) => panel.open(),
  'a note': (panel) => panel.openNote('recipes'),
};

/// The panel on the note `gifts`, over the saving of the notes.
Future<(NoteWritesScene, NotesPanelNotifier)> _openGifts(
  WidgetTester tester,
) async {
  final scene = await NoteWritesScene.of(tester);
  final panel = scene.container.read(notesPanelProvider.notifier)
    ..openNote('gifts');
  return (scene, panel);
}

void main() {
  for (final MapEntry(key: name, value: leave) in _waysOut.entries) {
    testWidgets('$name saves what waits at once', (tester) async {
      final (scene, panel) = await _openGifts(tester);
      scene.writes.change('gifts', body: 'um');

      leave(panel);
      await scene.wait(0);

      expect(scene.notes.written, [(id: 'gifts', title: null, body: 'um')]);
      expect(scene.status, NoteSaveStatus.saved);
    });
  }

  testWidgets('what does not leave the note waits for its time, and then is '
      'saved by closing from the list too', (tester) async {
    final (scene, panel) = await _openGifts(tester);
    scene.notes.refused.add('gifts');
    scene.writes.change('gifts', body: 'um');

    panel
      ..openNote('gifts')
      ..open()
      ..toggleFolder('house')
      ..ask(const NamingFolder());
    await scene.wait(0);
    expect(scene.notes.written, isEmpty);

    panel.back();
    await scene.wait(0);
    expect(scene.notes.written, hasLength(1));
    panel.close();
    await scene.wait(0);
    expect(scene.notes.written, hasLength(2));
  });

  for (final MapEntry(key: name, value: open) in _waysIn.entries) {
    testWidgets('opening $name begins with nothing said', (tester) async {
      final (scene, panel) = await _openGifts(tester);
      scene.writes.change('gifts', body: 'um');
      panel.close();
      await scene.wait(0);
      expect(scene.status, NoteSaveStatus.saved);

      open(panel);

      expect(scene.status, NoteSaveStatus.none);
    });

    testWidgets('opening $name with a refused text begins with the failure, '
        'and does not try again', (tester) async {
      final (scene, panel) = await _openGifts(tester);
      scene.notes.refused.add('gifts');
      scene.writes.change('gifts', body: 'um');
      panel.close();
      await scene.wait(0);

      open(panel);
      await scene.wait(0);

      expect(scene.status, NoteSaveStatus.failed);
      expect(scene.notes.written, hasLength(1));
    });
  }

  testWidgets('from one note to another, what was said of the first stays', (
    tester,
  ) async {
    final (scene, panel) = await _openGifts(tester);
    scene.writes.change('gifts', body: 'um');

    panel.openNote('recipes');
    await scene.wait(0);
    panel.back();

    expect(scene.status, NoteSaveStatus.saved);
  });
}
