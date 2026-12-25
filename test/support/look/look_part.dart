import 'dart:ui';

import 'package:terminasks/domain/settings/tone.dart';

/// A pixel of the photo of today's app, on the [side] of a part, and its color
/// in each tone. A color is null when that point was not measured in the tone.
typedef LookProbe = ({String side, Offset at, Color? dark, Color? light});

/// What was measured of one part of the screen of today's app.
final class LookPart {
  LookPart._({
    required this.rect,
    required this.text,
    required this.own,
    required this.size,
    required this.weight,
    required this.isStruck,
    required this.baseline,
    required this.opacity,
    required this.probes,
    required this._ink,
  });

  /// The part written in [json], an object of `board_look.json`.
  factory LookPart.fromJson(Map<String, Object?> json) {
    final [left, top, width, height] = _numbers(json['rect']);
    final ink = json['ink'] as List<Object?>? ?? const [null, null];
    return LookPart._(
      rect: Rect.fromLTWH(left, top, width, height),
      text: json['text'] as String?,
      own: json['own'] as String?,
      size: (json['size'] as num?)?.toDouble(),
      weight: json['weight'] as int?,
      isStruck: json['strike'] as bool? ?? false,
      baseline: json['baseline'] as int?,
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1,
      probes: [
        for (final probe in json['probes'] as List<Object?>? ?? const [])
          _probe(probe),
      ],
      ink: (dark: _colorOrNull(ink.first), light: _colorOrNull(ink.last)),
    );
  }

  /// Where it is in the window.
  final Rect rect;

  /// Everything that is written in it, or null when it has no text of its own.
  final String? text;

  /// What of [text] is not inside another part, when that is not all of it.
  final String? own;

  /// The size of its letters.
  final double? size;

  /// The weight of its letters.
  final int? weight;

  /// Whether a line crosses its text.
  final bool isStruck;

  /// The first row of the window without the ink of its letters, in their first
  /// line. Null when it has none, or when no row was clearly that one.
  final int? baseline;

  /// How much of it is seen, from 0 to 1, with everything around it.
  final double opacity;

  /// The pixels whose color was measured.
  final List<LookProbe> probes;

  final ({Color? dark, Color? light}) _ink;

  /// The color of its letters in [tone].
  Color? inkIn(Tone tone) => tone == Tone.dark ? _ink.dark : _ink.light;
}

LookProbe _probe(Object? json) {
  final [side, x, y, dark, light] = json as List<Object?>;
  final [left, top] = _numbers([x, y]);
  return (
    side: side as String,
    at: Offset(left, top),
    dark: _colorOrNull(dark),
    light: _colorOrNull(light),
  );
}

List<double> _numbers(Object? list) {
  return [
    for (final number in (list as List<Object?>).cast<num>()) number.toDouble(),
  ];
}

/// The color written as `#RRGGBB` or `#RRGGBBAA`.
Color? _colorOrNull(Object? code) {
  if (code == null) {
    return null;
  }
  final digits = (code as String).substring(1);
  final opacity = digits.length == 8 ? digits.substring(6) : 'FF';
  return Color(int.parse('$opacity${digits.substring(0, 6)}', radix: 16));
}
