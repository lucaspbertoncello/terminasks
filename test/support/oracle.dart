import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:terminasks/domain/settings/tone.dart';

/// The colors of today's app in [tone], by their names in `TerminalColors`.
Map<String, Color> oracleColors(Tone tone) {
  final colors = _section(_read('theme_colors.json'), tone);
  return {
    for (final MapEntry(key: token, value: channels) in colors.entries)
      _fieldName(token): switch (_numbers(channels)) {
        [final red, final green, final blue, final opacity] => Color.fromRGBO(
          red.toInt(),
          green.toInt(),
          blue.toInt(),
          opacity.toDouble(),
        ),
        _ => throw FormatException('$token is not a color'),
      },
  };
}

/// What the clock of today's app shows at each of the recorded moments.
List<({DateTime now, String label})> oracleClockLabels() {
  final labels = _read('clock_labels.json') as List<Object?>;
  return [
    for (final entry in labels.cast<Map<String, Object?>>())
      (
        now: DateTime.parse(entry['now'] as String),
        label: entry['label'] as String,
      ),
  ];
}

/// Where today's app draws each piece of its two bars in [tone], on a screen
/// of 1920 x 1080, by the names in the file.
Map<String, Rect> oracleLayout(Tone tone) {
  final pieces = _section(_read('layout_1920x1080.json'), tone);
  return {
    for (final MapEntry(key: name, value: box) in pieces.entries)
      name: switch (_numbers(box)) {
        [final left, final top, final width, final height] => Rect.fromLTWH(
          left.toDouble(),
          top.toDouble(),
          width.toDouble(),
          height.toDouble(),
        ),
        _ => throw FormatException('$name is not a rectangle'),
      },
  };
}

Object? _read(String name) {
  return jsonDecode(File('test/oracle/$name').readAsStringSync());
}

Map<String, Object?> _section(Object? file, Tone tone) {
  return (file as Map<String, Object?>)[tone.code] as Map<String, Object?>;
}

List<num> _numbers(Object? list) => (list as List<Object?>).cast<num>();

/// Turns `bg-1` into `bg1` and `on-accent` into `onAccent`.
String _fieldName(String token) {
  return token.replaceAllMapped(
    RegExp('-(.)'),
    (match) => (match[1] ?? '').toUpperCase(),
  );
}
