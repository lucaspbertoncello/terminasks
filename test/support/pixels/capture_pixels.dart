import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' hide Image;
import 'package:flutter_test/flutter_test.dart';

/// Marks the [RepaintBoundary] around what is captured.
const Key capturedKey = ValueKey('captured');

/// What is on the screen, pixel by pixel.
final class ScreenPixels {
  ScreenPixels._(this.width, this.height, this._bytes);

  /// How many physical pixels the screen has from left to right.
  final int width;

  /// How many physical pixels the screen has from top to bottom.
  final int height;

  // Four bytes each: red, green, blue and opacity.
  final ByteData _bytes;

  /// The color of the pixel in the column [x] and in the row [y].
  Color at(int x, int y) {
    return Color(_rgbaToArgb(_bytes.getUint32((y * width + x) * 4)));
  }

  /// The colors of the column [x], from top to bottom.
  List<Color> column(int x) => [for (var y = 0; y < height; y++) at(x, y)];

  static int _rgbaToArgb(int rgba) => (rgba & 0xFF) << 24 | rgba >> 8;
}

/// Reads the pixels of what is inside [capturedKey].
Future<ScreenPixels> capturePixels(WidgetTester tester) {
  return _capture(
    tester,
    ImageByteFormat.rawRgba,
    (image, bytes) => ScreenPixels._(image.width, image.height, bytes),
  );
}

/// Draws what is inside [capturedKey] as the bytes of a PNG file.
Future<Uint8List> capturePng(WidgetTester tester) {
  return _capture(
    tester,
    ImageByteFormat.png,
    (_, bytes) => Uint8List.sublistView(bytes),
  );
}

Future<T> _capture<T extends Object>(
  WidgetTester tester,
  ImageByteFormat format,
  T Function(Image image, ByteData bytes) read,
) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(capturedKey),
  );
  // The engine answers outside the false time of the tests.
  final captured = await tester.runAsync(() async {
    final image = await boundary.toImage(
      pixelRatio: tester.view.devicePixelRatio,
    );
    final bytes = await image.toByteData(format: format);
    if (bytes == null) {
      throw StateError('The engine returned no pixels.');
    }
    final result = read(image, bytes);
    image.dispose();
    return result;
  });
  if (captured == null) {
    throw StateError('The screen was not captured.');
  }
  return captured;
}
