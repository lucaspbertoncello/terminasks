import 'package:flutter/painting.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/font_measures.dart';

/// The sizes of text of the app, in one of its fonts.
///
/// The styles bring no color. The weight changes with `copyWith(fontWeight:)`;
/// a `wght` among the `fontVariations` would override it.
final class TerminalTypography {
  /// Creates the type scale in [font].
  factory TerminalTypography({required AppFont font}) {
    final plain = TextStyle(
      fontFamily: font.label,
      // It has the arrows and the lines that some of the others lack.
      fontFamilyFallback: font == AppFont.geist ? null : [AppFont.geist.label],
      fontFeatures: _features,
      // By itself it opens wider than in the app of today.
      fontVariations: font == AppFont.martian
          ? const [FontVariation.width(100)]
          : null,
      leadingDistribution: TextLeadingDistribution.even,
      fontWeight: FontWeight.w400,
    );
    return TerminalTypography._(plain, fontMeasures(plain));
  }

  TerminalTypography._(this._plain, this._measures);

  /// The line of [body] and of [title].
  static const double bodyLine = 24;

  /// The line of [small].
  static const double smallLine = 20;

  /// The line of [block].
  static const double blockLine = 18;

  /// The size of the small text.
  static const double smallSize = 13;

  static const double _bodySize = 15;
  static const double _titleSize = 16;

  // How far the height given to the engine may be from the line: it rounds it,
  // and the box keeps the height of the line.
  static const double _heightSlack = 0.45;

  // As in the app of today. A font without a slashed zero ignores it.
  static const List<FontFeature> _features = [
    FontFeature.disable('liga'),
    FontFeature.disable('clig'),
    FontFeature.disable('calt'),
    FontFeature.enable('zero'),
  ];

  static const List<FontFeature> _numberFeatures = [
    ..._features,
    FontFeature.tabularFigures(),
  ];

  // What all the styles have.
  final TextStyle _plain;

  final FontMeasures _measures;

  /// Running text and controls: 15 px on a line of 24.
  late final TextStyle body = _styleOf(_bodySize, bodyLine);

  /// What is written in a field of one line, at the size of [body].
  late final TextStyle field = _styleOf(_bodySize, bodyLine, isField: true);

  /// Descriptions, labels and the status bar: 13 px on a line of 20.
  late final TextStyle small = _styleOf(smallSize, smallLine);

  /// What is written in a field of one line, at the size of [small].
  late final TextStyle smallField = _styleOf(
    smallSize,
    smallLine,
    isField: true,
  );

  /// A notice that floats over the app: [small] on a line of 17.55.
  late final TextStyle notice = _styleOf(smallSize, 17.55);

  /// The text of a block and of a chip of the agenda: [small] on a line of 18.
  late final TextStyle block = _styleOf(smallSize, blockLine);

  /// Text of the size of [small] on a line of 24 px.
  late final TextStyle spacedSmall = _styleOf(smallSize, bodyLine);

  /// The name of a key on its cap: 13 px on a line of 13, medium.
  late final TextStyle keyName = _styleOf(
    smallSize,
    smallSize,
  ).copyWith(fontWeight: FontWeight.w500);

  /// The title of a card or of a screen: 16 px on a line of 24, semibold.
  late final TextStyle title = _styleOf(
    _titleSize,
    bodyLine,
  ).copyWith(fontWeight: FontWeight.w600);

  /// The hour beside the date: 22 px on a line of 28, semibold, with its
  /// letters a little closer.
  late final TextStyle hour = _styleOf(
    22,
    28,
  ).copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.22);

  /// A number of the summary of the heatmap: 18 px on a line of 24, semibold,
  /// with digits of the same width.
  late final TextStyle figure = _styleOf(
    18,
    bodyLine,
  ).copyWith(fontWeight: FontWeight.w600, fontFeatures: _numberFeatures);

  /// The year in the bar of the heatmap: [title] on a line of 20 px, with digits
  /// of the same width.
  late final TextStyle compactTitle = _styleOf(
    _titleSize,
    smallLine,
  ).copyWith(fontWeight: FontWeight.w600, fontFeatures: _numberFeatures);

  /// From the top of its line, the row on which the letters of [style], one of
  /// these styles, stand on a screen at 100%.
  double rowOf(TextStyle style) {
    final TextStyle(:fontSize, :height) = style;
    if (fontSize == null || height == null) {
      throw ArgumentError.value(style, 'style', 'It has no size or no line');
    }
    final (:ascent, :descent) = _lettersAt(fontSize);
    final room = fontSize * height - (ascent + descent);
    return (room / 2 + ascent).roundToDouble();
  }

  /// The cursor among the letters of [style], one of these styles, as a browser
  /// has it on a screen at 100%: from the top of its line, where it starts, and
  /// how high it is. It goes as far from the row of the letters as they do, and
  /// not as the line.
  ({double top, double height}) cursorOf(TextStyle style) {
    final row = rowOf(style);
    final (:ascent, :descent) = _lettersAt(style.fontSize ?? _bodySize);
    final above = ascent.roundToDouble();
    return (top: row - above, height: above + descent.roundToDouble());
  }

  /// The style of letters of [size] on a [line], which stand where a browser
  /// puts them. In a field of one line, what is left of an odd room goes above
  /// them, and not below.
  ///
  /// The browser rounds the font before it centers the letters, and the engine
  /// only rounds at the end: it is given the height that takes it to the same
  /// row, as far as the box keeps the height of the line.
  TextStyle _styleOf(double size, double line, {bool isField = false}) {
    final (:ascent, :descent) = _lettersAt(size);
    final above = (line - (ascent.round() + descent.round())) / 2;
    final row = (isField ? above.ceil() : above.floor()) + ascent.round();
    final box = line.round();
    final height = (2 * row - ascent + descent).clamp(
      box - _heightSlack,
      box + _heightSlack,
    );
    return _plain.copyWith(fontSize: size, height: height / size);
  }

  FontMeasures _lettersAt(double size) {
    final (:ascent, :descent) = _measures;
    return (ascent: ascent * size, descent: descent * size);
  }
}
