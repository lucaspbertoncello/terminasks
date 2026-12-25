import 'dart:math';
import 'dart:ui';

/// Mixes [share] of [first], from 0 to 1, with [second] for the rest, as
/// `color-mix(in oklab, first share, second)` does in CSS.
///
/// Both have to be opaque: [fadeColor] is what makes a color transparent.
Color mixColors(Color first, double share, Color second) {
  assert(first.a == 1 && second.a == 1, 'Only opaque colors are mixed here');
  final one = _toOklab(first);
  final other = _toOklab(second);
  return _fromOklab((
    lightness: lerpDouble(other.lightness, one.lightness, share) ?? 0,
    a: lerpDouble(other.a, one.a, share) ?? 0,
    b: lerpDouble(other.b, one.b, share) ?? 0,
  ));
}

/// Leaves only [share] of the opacity of [color], from 0 to 1, as
/// `color-mix(in oklab, color share, transparent)` does in CSS.
Color fadeColor(Color color, double share) {
  return color.withValues(alpha: color.a * share);
}

/// A color in Oklab, where the middle of two colors looks like the middle.
typedef _Oklab = ({double lightness, double a, double b});

// The matrices of https://bottosson.github.io/posts/oklab.
_Oklab _toOklab(Color color) {
  final red = _toLinear(color.r);
  final green = _toLinear(color.g);
  final blue = _toLinear(color.b);
  final l = _cubeRoot(
    0.4122214708 * red + 0.5363325363 * green + 0.0514459929 * blue,
  );
  final m = _cubeRoot(
    0.2119034982 * red + 0.6806995451 * green + 0.1073969566 * blue,
  );
  final s = _cubeRoot(
    0.0883024619 * red + 0.2817188376 * green + 0.6299787005 * blue,
  );
  return (
    lightness: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

Color _fromOklab(_Oklab color) {
  final (:lightness, :a, :b) = color;
  final l = pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3);
  final m = pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3);
  final s = pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3);
  return Color.from(
    alpha: 1,
    red: _toGamma(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
    green: _toGamma(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
    blue: _toGamma(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s),
  );
}

double _cubeRoot(double value) => pow(value, 1 / 3).toDouble();

/// The light that a [channel] of sRGB stands for.
double _toLinear(double channel) {
  return channel <= 0.04045
      ? channel / 12.92
      : pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

/// The channel of sRGB that stands for [light], which a mix may leave a hair
/// outside of what a screen shows.
double _toGamma(double light) {
  final shown = light.clamp(0.0, 1.0);
  return shown <= 0.0031308
      ? shown * 12.92
      : 1.055 * pow(shown, 1 / 2.4) - 0.055;
}
