import 'dart:ui' show PictureRecorder;

import 'package:flutter/painting.dart';

/// How much ink [style] spends to write `terminasks` at 60 px. The size of
/// [style] does not count.
Future<int> inkOf(TextStyle style) {
  return inkAsWritten('terminasks', style.copyWith(fontSize: 60));
}

/// How much ink [style] spends to write [text]: the sum of the opacity of every
/// pixel.
Future<int> inkAsWritten(String text, TextStyle style) async {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: style.copyWith(color: const Color(0xFF000000)),
    ),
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
  image.dispose();
  picture.dispose();
  painter.dispose();
  if (pixels == null) {
    throw StateError('The engine returned no pixels.');
  }

  var ink = 0;
  for (var alpha = 3; alpha < pixels.lengthInBytes; alpha += 4) {
    ink += pixels.getUint8(alpha);
  }
  return ink;
}
