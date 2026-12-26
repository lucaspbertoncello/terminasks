/// The preferences that the app saves.
enum SettingKey {
  /// The dark or light mode.
  mode('mode'),

  /// The options chosen in the filter of the board.
  boardFilter('board_filter'),

  /// The view the app opens on.
  view('view'),

  /// How tall the hours of the agenda are.
  agendaRowHeight('agenda_row_height'),

  /// How wide each day of the agenda is.
  agendaDayWidth('agenda_day_width'),

  /// Whether the app plays its sounds.
  sound('sound'),

  /// The font of all the text.
  font('font'),

  /// What the color of a day of the heatmap measures.
  heatMeasure('heat_measure'),

  /// What a click on the heatmap chooses.
  heatUnit('heat_unit'),

  /// The categories that count in the heatmap.
  heatCategories('heat_categories');

  const SettingKey(this.code);

  /// The name under which the preference is saved. It never changes.
  final String code;
}
