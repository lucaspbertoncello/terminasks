import 'package:flutter/painting.dart';

/// The three sizes of text of the app, in its monospaced font.
///
/// The styles bring no color. The weight changes with `copyWith(fontWeight:)`;
/// a `fontVariations` here would override it.
final class TerminalTypography {
  /// Creates the type scale.
  const TerminalTypography();

  /// The line of [body] and of [title].
  static const double bodyLine = 24;

  /// The line of [small].
  static const double smallLine = 20;

  static const String _family = 'Geist Mono';

  // As in the app of today. Geist Mono has no slashed zero, and ignores it.
  static const List<FontFeature> _features = [
    FontFeature.disable('liga'),
    FontFeature.disable('clig'),
    FontFeature.disable('calt'),
    FontFeature.enable('zero'),
  ];

  /// Running text and controls: 15 px on a line of 24.
  TextStyle get body => const TextStyle(
    fontFamily: _family,
    fontFeatures: _features,
    fontSize: 15,
    height: bodyLine / 15,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );

  /// Descriptions, labels and the status bar: 13 px on a line of 20.
  TextStyle get small => const TextStyle(
    fontFamily: _family,
    fontFeatures: _features,
    fontSize: 13,
    height: smallLine / 13,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );

  /// The title of a card or of a screen: 16 px on a line of 24, semibold.
  TextStyle get title => const TextStyle(
    fontFamily: _family,
    fontFeatures: _features,
    fontSize: 16,
    height: bodyLine / 16,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w600,
  );
}
