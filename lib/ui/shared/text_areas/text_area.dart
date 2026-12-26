import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A stretch of a text that reacts by itself, under the letters.
final class TextArea {
  /// Creates the area of the units of the text from [start] up to [end].
  const TextArea({
    required this.start,
    required this.end,
    required this.builder,
    this.reach = EdgeInsets.zero,
    this.takesLine = false,
  });

  /// The first unit of the text that is in it.
  final int start;

  /// The first one after it.
  final int end;

  /// Draws it, in the box that `boundsOf` gives.
  ///
  /// The pieces are where it is: one rectangle for each line it takes, from the
  /// corner of the whole text. They change while the text is laid out: a painter
  /// may listen to them, and a widget may not.
  final Widget Function(
    BuildContext context,
    ValueListenable<List<Rect>> pieces,
  )
  builder;

  /// How far beyond the letters each piece goes. The mouse finds it as far as
  /// the box of the text, with its `sides`.
  final EdgeInsets reach;

  /// Whether a piece is as high as its line, and not only as the letters.
  final bool takesLine;
}
