import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/links/link_actions.dart';
import 'package:terminasks/ui/notes/links/link_actions_provider.dart';
import 'package:terminasks/ui/notes/links/link_opener_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/fakes/fake_clipboard.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_note_links.dart';
import '../../../support/sound/recorded_sounds.dart';
import '../../../support/sound/steps/note_steps.dart';
import '../../../support/sound/test_moments.dart';

const String _address = 'https://www.example.com';

void main() {
  late RecordedSounds sounds;

  // What had been heard as the system was asked to open the address.
  List<AppSound>? heardBefore;

  /// The actions over a system that opens an address or not, as [canOpen] says.
  LinkActions actions({bool canOpen = true}) {
    sounds = RecordedSounds();
    final container = ProviderContainer.test(
      overrides: [
        soundPlayerProvider.overrideWithValue(sounds.play),
        linkOpenerProvider.overrideWithValue((_) async {
          heardBefore = sounds.asked;
          return canOpen;
        }),
      ],
    );
    return container.read(linkActionsProvider);
  }

  for (final canOpen in [true, false]) {
    testWidgets('a link is heard before the system is asked to open it, which '
        '${canOpen ? 'does' : 'does not'}', (tester) async {
      await actions(canOpen: canOpen).open(_address);

      expect(heardBefore, [AppSound.navigate]);
      // The message of a failure has its own sound, where it is shown.
      expect(sounds.asked, [AppSound.navigate]);
      await tester.pump(const Duration(seconds: 3));
    });
  }

  testWidgets('a link whose address is changed in the open note is told and '
      'heard', (tester) async {
    sounds = RecordedSounds();
    await openToday(tester, sounds);
    await followNoteLink(tester, 'dinner');
    await selectInNote('elevador')(tester);
    sounds.clear();

    await pasteInNote('https://casa.example.com/novo')(tester);

    final message = tester.container().read(statusMessageProvider);
    expect(message?.text, 'link trocado');
    expect(sounds.asked, [AppSound.save]);
    await tester.pump(const Duration(seconds: 2));
  }, variant: onWindows);

  testWidgets('a link is heard as its change is told', (tester) async {
    actions().tellChanged();

    expect(sounds.asked, [AppSound.save]);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a link is heard as it is copied, and not when another program '
      'holds the clipboard', (tester) async {
    final clipboard = FakeClipboard(tester)..isHeld = true;
    final links = actions();

    await links.copy(_address);
    expect(sounds.asked, isEmpty);

    clipboard.isHeld = false;
    await links.copy(_address);
    expect(clipboard.text, _address);
    expect(sounds.asked, [AppSound.save]);
    await tester.pump(const Duration(seconds: 2));
  });
}
