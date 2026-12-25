import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pump/pump_themed.dart';
import 'capture_pixels.dart';
import 'ink_columns.dart';

const Color _ground = Color(0xFFFFFFFF);

void main() {
  testWidgets('tells the columns painted in each area, from its left side', (
    tester,
  ) async {
    await pumpThemed(
      tester,
      const RepaintBoundary(
        key: capturedKey,
        child: ColoredBox(
          color: _ground,
          child: Stack(
            children: [
              Positioned(
                left: 12,
                top: 5,
                child: SizedBox(
                  width: 6,
                  height: 1,
                  child: ColoredBox(color: Color(0xFF000000)),
                ),
              ),
            ],
          ),
        ),
      ),
      physicalSize: const Size(40, 20),
    );

    final ink = inkColumns(await capturePixels(tester), const [
      Rect.fromLTRB(10, 0, 30, 10),
      Rect.fromLTRB(14, 5, 16, 6),
      Rect.fromLTRB(10, 6, 30, 20),
    ], ground: _ground);

    expect(ink, [(first: 2, last: 7), (first: 0, last: 1), null]);
  });
}
