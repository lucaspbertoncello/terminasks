/// The preferences that the app saves.
enum SettingKey {
  /// The dark or light mode.
  mode('mode'),

  /// The options chosen in the filter of the board.
  boardFilter('board_filter');

  const SettingKey(this.code);

  /// The name under which the preference is saved. It never changes.
  final String code;
}
