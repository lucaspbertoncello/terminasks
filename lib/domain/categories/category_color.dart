/// The eight colors of a category, in the order in which new ones take them.
enum CategoryColor {
  /// Blue, the first one.
  blue(code: 'blue'),

  /// Cyan.
  cyan(code: 'cyan'),

  /// Green.
  green(code: 'green'),

  /// Yellow.
  yellow(code: 'yellow'),

  /// Orange.
  orange(code: 'orange'),

  /// Red.
  red(code: 'red'),

  /// Violet.
  violet(code: 'violet'),

  /// Pink.
  pink(code: 'pink');

  const CategoryColor({required this.code});

  /// What is saved for this color.
  final String code;
}
