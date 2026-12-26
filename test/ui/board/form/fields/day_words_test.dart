import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/form/fields/day_words.dart';

import '../../../../support/pixels/capture_pixels.dart';
import '../../../../support/pump/pump_themed.dart';

/// Shows the words of a today in a room of [width].
Future<void> _pump(WidgetTester tester, double width) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: DayWords(Day(2026, 12, 24), isToday: true),
        ),
      ),
    ),
  );
}

Rect _place(WidgetTester tester, String word) {
  return tester.getRect(find.text(word));
}

void main() {
  // 3, 10 and 4 letters of 9 px, with 8 px between the words.
  const whole = 169.0;

  testWidgets('the weekday, the date and hoje are on one line', (tester) async {
    await _pump(tester, whole);

    expect(_place(tester, 'qui').topLeft, Offset.zero);
    expect(_place(tester, '24/12/2026').topLeft, const Offset(35, 0));
    expect(_place(tester, 'hoje').topLeft, const Offset(133, 0));
  });

  testWidgets('hoje is out of sight when it does not fit whole, and the rest '
      'stays', (tester) async {
    await _pump(tester, whole - 1);

    expect(tester.getSize(find.byType(DayWords)).height, 24);
    expect(_place(tester, 'qui').topLeft, Offset.zero);
    expect(_place(tester, '24/12/2026').topLeft, const Offset(35, 0));
    expect(_place(tester, 'hoje').top, greaterThanOrEqualTo(24));
    expect(find.text('hoje').hitTestable(), findsNothing);
    final photo = await capturePixels(tester);
    final below = {
      for (var y = 24; y < 48; y++)
        for (var x = 0; x < whole; x++) photo.at(x, y),
    };
    expect(below, {const Color(0x00000000)});
  });
}
