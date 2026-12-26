import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// Whether the hours or the days of the agenda are being dragged.
final NotifierProvider<AgendaResizeNotifier, bool> agendaResizeProvider =
    NotifierProvider(AgendaResizeNotifier.new);

/// Tells when the size of the agenda begins to be dragged and when it is let
/// go: meanwhile nothing of it is saved.
class AgendaResizeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  /// The hours or the days are in the hand from now on.
  void start() {
    ref.read(agendaSizeProvider.notifier).holdSaves();
    state = true;
  }

  /// They are let go: the size is saved if it [hasChanged], and otherwise is
  /// again the one of the start. Another size is heard. It does nothing when the
  /// app is gone.
  void end({required bool hasChanged}) {
    if (!ref.mounted || !state) {
      return;
    }
    final size = ref.read(agendaSizeProvider.notifier);
    if (size.releaseSaves(hasChanged: hasChanged)) {
      ref.read(playSoundProvider)(AppSound.drop);
    }
    // Last: whoever waits for the drag to end comes after its write.
    state = false;
  }
}
