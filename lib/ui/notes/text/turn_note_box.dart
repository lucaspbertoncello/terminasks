import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/notes/text/note_text_saver.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// What is heard as a box is turned, in the reading or in the field.
void hearBoxTurned(WidgetRef ref) => ref.read(playSoundProvider)(AppSound.tick);

/// Turns the box that the reading of [text] shows on [line], from 0, which is
/// heard, and hands it to [saver]. False when there is none to turn, or when
/// the note is gone.
bool turnNoteBox(
  WidgetRef ref,
  NoteTextController text,
  NoteTextSaver saver,
  int line,
) {
  final isTurned = saver.isInBook && text.toggleLine(line);
  if (isTurned) {
    hearBoxTurned(ref);
    saver.save(text.body);
  }
  return isTurned;
}
