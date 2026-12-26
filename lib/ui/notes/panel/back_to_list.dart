import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// Goes from the open note back to the list, as the person asked by the button
/// or by the key. The list that comes because the note is gone is not heard.
void backToList(WidgetRef ref) {
  ref.read(playSoundProvider)(AppSound.navigate);
  ref.read(notesPanelProvider.notifier).back();
}
