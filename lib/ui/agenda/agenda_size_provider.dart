import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// How big the hours and the days of the agenda are now.
final NotifierProvider<AgendaSizeNotifier, AgendaSize> agendaSizeProvider =
    NotifierProvider(AgendaSizeNotifier.new);

/// Changes the size of the agenda.
class AgendaSizeNotifier extends Notifier<AgendaSize> {
  @override
  AgendaSize build() => ref.watch(initialAgendaSizeProvider);

  /// Goes back to the standard size.
  void restore() {
    state = AgendaSize.standard;
    ref.read(playSoundProvider)(AppSound.tick);
  }
}
