import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/saved_sound.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/views/app_view.dart';

/// How the app looked when it was last used.
final class SavedLook {
  /// Creates the look.
  const SavedLook({
    required this.tone,
    required this.unknownTone,
    required this.font,
    required this.unknownFont,
    required this.filter,
    required this.view,
    required this.agendaSize,
    required this.heatChoice,
    required this.isSoundOn,
  });

  /// The tone in which the app starts.
  final Tone tone;

  /// What was saved as the tone, when the app does not know it.
  final String? unknownTone;

  /// The font in which the app starts.
  final AppFont font;

  /// What was saved as the font, when the app does not know it.
  final String? unknownFont;

  /// The filter the board opens with.
  final BoardFilter filter;

  /// The view the app opens on.
  final AppView view;

  /// The size the agenda opens in.
  final AgendaSize agendaSize;

  /// The choice the heatmap opens with.
  final HeatChoice heatChoice;

  /// Whether the app opens with its sounds on.
  final bool isSoundOn;
}

/// Reads how the app looked when it was last used. What was never saved, or
/// cannot be read, is the default.
Future<SavedLook> readSavedLook(SettingsRepository settings) async {
  final (:tone, unknown: unknownTone) = toneFromSaved(
    await settings.read(SettingKey.mode),
  );
  final (:font, unknown: unknownFont) = fontFromSaved(
    await settings.read(SettingKey.font),
  );
  return SavedLook(
    tone: tone,
    unknownTone: unknownTone,
    font: font,
    unknownFont: unknownFont,
    filter: filterFromSaved(await settings.read(SettingKey.boardFilter)),
    view: appViewFromSaved(await settings.read(SettingKey.view)),
    agendaSize: AgendaSize.fromSaved(
      hourHeight: await settings.read(SettingKey.agendaRowHeight),
      dayWidths: await settings.read(SettingKey.agendaDayWidth),
    ),
    heatChoice: HeatChoice.fromSaved(
      measure: await settings.read(SettingKey.heatMeasure),
      unit: await settings.read(SettingKey.heatUnit),
      categories: await settings.read(SettingKey.heatCategories),
    ),
    isSoundOn: soundFromSaved(await settings.read(SettingKey.sound)),
  );
}
