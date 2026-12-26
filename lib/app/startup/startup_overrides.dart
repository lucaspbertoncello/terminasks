import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';
import 'package:terminasks/ui/font/initial_font_provider.dart';
import 'package:terminasks/ui/heatmap/initial_heat_choice_provider.dart';
import 'package:terminasks/ui/sound/initial_sound_on_provider.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

/// What the providers of the app take from the [result] of a load.
List<Override> startupOverrides(StartupResult result) {
  return [
    initialToneProvider.overrideWithValue(switch (result) {
      StartupReady(:final tone) || StartupSwapping(:final tone) => tone,
      StartupFailed() => Tone.dark,
    }),
    initialFontProvider.overrideWithValue(switch (result) {
      StartupReady(:final font) || StartupSwapping(:final font) => font,
      StartupFailed() => AppFont.geist,
    }),
    // Only the app has sounds: the panel of the copies is silent over data that
    // did not open.
    initialSoundOnProvider.overrideWithValue(
      result is StartupReady && result.isSoundOn,
    ),
    if (result.backups case final backups?)
      backupFolderProvider.overrideWithValue(backups),
    if (result is StartupReady) ...[
      appDatabaseProvider.overrideWithValue(result.database),
      initialTodayProvider.overrideWithValue(result.today),
      initialFilterProvider.overrideWithValue(result.filter),
      initialViewProvider.overrideWithValue(result.view),
      initialAgendaSizeProvider.overrideWithValue(result.agendaSize),
      initialHeatChoiceProvider.overrideWithValue(result.heatChoice),
    ],
  ];
}
