import 'dart:ui';

/// Whether no channel of [one] is more than [slack] of its 255 away from
/// [other].
bool isCloseColor(Color one, Color other, int slack) {
  final (a, b) = (one.toARGB32(), other.toARGB32());
  return [0, 8, 16, 24].every((channel) {
    return ((a >> channel & 0xFF) - (b >> channel & 0xFF)).abs() <= slack;
  });
}

/// [color] as `#RRGGBB`, or `#RRGGBBAA` when something is seen through it.
String colorCode(Color? color) {
  if (color == null) {
    return 'none';
  }
  final digits = color.toARGB32().toRadixString(16).padLeft(8, '0');
  final opacity = digits.startsWith('ff') ? '' : digits.substring(0, 2);
  return '#${digits.substring(2)}$opacity'.toUpperCase();
}
