import 'package:terminasks/domain/shared/plain_text/plain_text.dart';

/// The fonts of the app, in the order in which the command goes through them.
enum AppFont {
  /// How the app starts.
  geist(code: 'geist', label: 'Geist Mono'),

  /// JetBrains Mono.
  jetbrains(code: 'jetbrains', label: 'JetBrains Mono'),

  /// IBM Plex Mono.
  plex(code: 'plex', label: 'IBM Plex Mono'),

  /// Fira Code.
  fira(code: 'fira', label: 'Fira Code'),

  /// Source Code Pro.
  source(code: 'source', label: 'Source Code Pro'),

  /// Roboto Mono.
  roboto(code: 'roboto', label: 'Roboto Mono'),

  /// Space Mono, which only has two weights.
  space(code: 'space', label: 'Space Mono'),

  /// Inconsolata.
  inconsolata(code: 'inconsolata', label: 'Inconsolata'),

  /// Ubuntu Mono, which only has two weights.
  ubuntu(code: 'ubuntu', label: 'Ubuntu Mono'),

  /// Martian Mono, the widest one.
  martian(code: 'martian', label: 'Martian Mono');

  const AppFont({required this.code, required this.label});

  /// What is typed and saved for this font.
  final String code;

  /// The name of this font on screen, which is also that of its family.
  final String label;

  /// The font after this one; after the last one, the first.
  AppFont get next => values[(index + 1) % values.length];
}

/// The font of an app where none was chosen.
const AppFont standardFont = AppFont.geist;

/// The first font whose code starts with what was [typed], whatever the case
/// and the accents. Null when there is none, or when nothing was typed.
AppFont? fontStartingWith(String typed) {
  final start = plainText(typed);
  if (start.isEmpty) {
    return null;
  }
  return AppFont.values
      .where((font) => font.code.startsWith(start))
      .firstOrNull;
}

/// What the screen tells of a font that was [typed], or saved, and is none.
String unknownFontText(String typed) => 'E186: fonte não encontrada: $typed';

/// Reads the font that was [saved], by its whole code.
///
/// The font is [standardFont] when nothing was saved and when the code is not
/// known; in the second case, `unknown` brings the code back.
({AppFont font, String? unknown}) fontFromSaved(String? saved) {
  for (final font in AppFont.values) {
    if (font.code == saved) {
      return (font: font, unknown: null);
    }
  }
  return (font: standardFont, unknown: saved);
}
