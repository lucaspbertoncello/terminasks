import 'dart:ui';

import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

/// The clay palette in [tone]: warm charcoal or paper, with one clay accent.
TerminalColors clayPalette(Tone tone) => switch (tone) {
  Tone.dark => _dark,
  Tone.light => _light,
};

const TerminalColors _dark = TerminalColors(
  bg: Color(0xFF1F1E1D),
  bg1: Color(0xFF262624),
  bg2: Color(0xFF2B2A27),
  bg3: Color(0xFF33322F),
  line: Color(0xFF34332F),
  line2: Color(0xFF46453F),
  fg: Color(0xFFF5F3EC),
  fg2: Color(0xFFC6C3B8),
  fg3: Color(0xFF9E9B91),
  blue: Color(0xFFA9B4F5),
  cyan: Color(0xFF86C6BC),
  green: Color(0xFF93C99D),
  yellow: Color(0xFFE9C77E),
  orange: Color(0xFFEDA984),
  red: Color(0xFFF08A8E),
  violet: Color(0xFFBBA6F5),
  pink: Color(0xFFEE9DC6),
  accent: Color(0xFFD97757),
  onAccent: Color(0xFF1F1E1D),
  brand: Color(0xFFD97757),
  lateLine: Color(0xFF5A3532),
  shadow: Color.fromRGBO(0, 0, 0, 0.55),
  scrim: Color.fromRGBO(4, 6, 10, 0.62),
  hot: Color(0xFFD97757),
  onHot: Color(0xFF1F1E1D),
  spark: Color(0xFFFFF1DE),
);

const TerminalColors _light = TerminalColors(
  bg: Color(0xFFFAF9F5),
  bg1: Color(0xFFF2F0E8),
  bg2: Color(0xFFFFFFFF),
  bg3: Color(0xFFEBE8DE),
  line: Color(0xFFE4E1D6),
  line2: Color(0xFFCDC9BB),
  fg: Color(0xFF1F1E1D),
  fg2: Color(0xFF55534C),
  fg3: Color(0xFF73716A),
  blue: Color(0xFF4257B8),
  cyan: Color(0xFF1B7468),
  green: Color(0xFF2E7A45),
  yellow: Color(0xFF8A6300),
  orange: Color(0xFFB5551F),
  red: Color(0xFFC0343B),
  violet: Color(0xFF6548C7),
  pink: Color(0xFFB33A7B),
  accent: Color(0xFFC15F3C),
  onAccent: Color(0xFFFFFFFF),
  brand: Color(0xFFC15F3C),
  lateLine: Color(0xFFE8BDB9),
  shadow: Color.fromRGBO(70, 55, 30, 0.22),
  scrim: Color.fromRGBO(40, 36, 30, 0.34),
  hot: Color(0xFFA94E2F),
  onHot: Color(0xFFFFFFFF),
  spark: Color(0xFFFF9A57),
);
