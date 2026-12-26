import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/sound/recorded_sounds.dart';

const AppSound _open = AppSound.open;
const AppSound _close = AppSound.close;
const AppSound _tick = AppSound.tick;

void main() {
  late RecordedSounds sounds;
  late NotesPanelNotifier panel;

  setUp(() {
    sounds = RecordedSounds();
    panel = ProviderContainer.test(
      overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
    ).read(notesPanelProvider.notifier);
  });

  test('the panel is heard as it opens and as it closes, and not when it is '
      'already so', () {
    panel
      ..close()
      ..open()
      ..open();
    expect(sounds.asked, [_open]);

    panel
      ..close()
      ..close();
    expect(sounds.asked, [_open, _close]);

    panel
      ..toggle()
      ..toggle();
    expect(sounds.asked, [_open, _close, _open, _close]);
  });

  test('a note is heard only when it opens the panel, and the list that comes '
      'back is not', () {
    panel
      ..openNote('n1')
      ..openNote('n2')
      ..back();

    expect(sounds.asked, [_open]);
  });

  test('a folder is heard as it folds and as it unfolds, and not when it '
      'opens for a note', () {
    panel
      ..toggleFolder('f1')
      ..toggleFolder('f1');
    expect(sounds.asked, [_tick, _tick]);

    panel
      ..toggleFolder('f1')
      ..unfold('f1');
    expect(sounds.asked, [_tick, _tick, _tick]);
  });
}
