import 'package:flutter/painting.dart';

/// The sizes of text of the app, in its monospaced font.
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

  /// The line of [block].
  static const double blockLine = 18;

  /// The size of the small text.
  static const double smallSize = 13;

  // The line of [notice].
  static const double _noticeLine = 17.55;

  // A browser rounds the height of the letters before it puts them in the
  // middle of the line, and Flutter only rounds at the end: at the full height
  // of the line, the letters of [small] and [title] would stand 1 px lower than
  // today.
  // The engine rounds the line up again, so its box keeps the whole height.
  static const double _browserRounding = 0.45;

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
    height: (bodyLine - _browserRounding) / 15,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );

  /// Descriptions, labels and the status bar: 13 px on a line of 20.
  TextStyle get small => const TextStyle(
    fontFamily: _family,
    fontFeatures: _features,
    fontSize: smallSize,
    height: (smallLine - _browserRounding) / smallSize,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );

  /// What is written in a field, at the size of [small].
  ///
  /// A browser lets the letters of such a field stand 1 px lower than those of
  /// a line of [small]: nothing is taken from its line.
  TextStyle get smallField => small.copyWith(height: smallLine / 13);

  /// A notice that floats over the app: [small] on a line of 17.55.
  TextStyle get notice {
    return small.copyWith(height: (_noticeLine - _browserRounding) / 13);
  }

  /// The text of a block and of a chip of the agenda: [small] on a line of 18.
  TextStyle get block {
    return small.copyWith(height: (blockLine - _browserRounding) / 13);
  }

  /// The title of a card or of a screen: 16 px on a line of 24, semibold.
  TextStyle get title => const TextStyle(
    fontFamily: _family,
    fontFeatures: _features,
    fontSize: 16,
    height: (bodyLine - _browserRounding) / 16,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w600,
  );

  /// A number of the summary of the heatmap: 18 px on a line of 24, semibold,
  /// with digits of the same width.
  TextStyle get figure {
    return title.copyWith(
      fontSize: 18,
      height: (bodyLine - _browserRounding) / 18,
      fontFeatures: _numberFeatures,
    );
  }

  /// The year in the bar of the heatmap: [title] on a line of 20 px, with digits
  /// of the same width.
  TextStyle get compactTitle {
    return title.copyWith(
      height: (smallLine - _browserRounding) / 16,
      fontFeatures: _numberFeatures,
    );
  }

  /// Text of the size of [small] on a line of 24 px.
  TextStyle get spacedSmall {
    return small.copyWith(height: (bodyLine - _browserRounding) / 13);
  }

  static const List<FontFeature> _numberFeatures = [
    ..._features,
    FontFeature.tabularFigures(),
  ];
}
