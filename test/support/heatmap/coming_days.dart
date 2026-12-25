import 'package:flutter/animation.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

/// The ground of each level of a day in the dark tone.
final List<Color> darkHeatLevels = TerminalTints(
  clayPalette(Tone.dark),
  Tone.dark,
).heatLevels;

/// How far a day is on its way in, from 0 to 1, so many [milliseconds] after
/// its week started, up to 500.
double arrivedAfter(int milliseconds) {
  return const Cubic(0.16, 1, 0.3, 1).transform(milliseconds / 500);
}
