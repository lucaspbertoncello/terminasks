/// The preferences that the app saves.
enum SettingKey {
  /// The dark or light mode.
  mode('mode');

  const SettingKey(this.code);

  /// The name under which the preference is saved. It never changes.
  final String code;
}
