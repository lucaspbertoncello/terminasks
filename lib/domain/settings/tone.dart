/// Whether the app is dark or light.
enum Tone {
  /// Light text on dark ground: how the app starts.
  dark(code: 'dark', label: 'escuro'),

  /// Dark text on light ground.
  light(code: 'light', label: 'claro');

  const Tone({required this.code, required this.label});

  /// What is saved for this tone.
  final String code;

  /// The name of this tone on screen.
  final String label;

  /// The other tone.
  Tone get opposite => switch (this) {
    Tone.dark => Tone.light,
    Tone.light => Tone.dark,
  };
}

/// What the screen tells of a tone that was [typed], or saved, and is none.
String unknownToneText(String typed) {
  return 'E187: modo desconhecido: $typed · use claro ou escuro';
}

/// Reads the tone that was [saved].
///
/// The tone is dark when nothing was saved and when the code is not known; in
/// the second case, `unknown` brings the code back.
({Tone tone, String? unknown}) toneFromSaved(String? saved) {
  for (final tone in Tone.values) {
    if (tone.code == saved) {
      return (tone: tone, unknown: null);
    }
  }
  return (tone: Tone.dark, unknown: saved);
}
