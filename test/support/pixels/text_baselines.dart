import 'dart:ui' show PictureRecorder;

import 'package:flutter/painting.dart';

/// The first row of pixels without ink under each line of [text] written in
/// [style].
Future<List<int>> textBaselines(TextStyle style, String text) {
  return spanBaselines(TextSpan(text: text, style: style));
}

/// The first row of pixels without ink under each line of [span], as high as
/// [strut] wants them. A transparent stretch has no ink.
Future<List<int>> spanBaselines(TextSpan span, {StrutStyle? strut}) async {
  final painter = TextPainter(
    text: span,
    strutStyle: strut,
    textDirection: TextDirection.ltr,
  )..layout();
  final recorder = PictureRecorder();
  painter.paint(Canvas(recorder), Offset.zero);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    painter.width.ceil(),
    painter.height.ceil(),
  );
  final pixels = await image.toByteData();
  final (width, height) = (image.width, image.height);
  image.dispose();
  picture.dispose();
  painter.dispose();
  if (pixels == null) {
    throw StateError('The engine returned no pixels.');
  }
  bool hasInk(int row) =>
      Iterable<int>.generate(width)
          .any((x) => pixels.getUint8((row * width + x) * 4 + 3) > 127);
  return [
    for (var row = 1; row < height; row++)
      if (hasInk(row - 1) && !hasInk(row)) row,
  ];
}
