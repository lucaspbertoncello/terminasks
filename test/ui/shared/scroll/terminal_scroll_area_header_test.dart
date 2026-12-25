import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/scroll_with_two_fingers.dart';
import '../../../support/input/turn_wheel.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_scroll_area.dart';

const Color _headerColor = Color(0xFF204060);
const Color _contentColor = Color(0xFF806040);

final Finder _header = find.byKey(const ValueKey('header'));

// Over the header: the area starts at (40, 20), and the header is 40 high.
const Offset _onHeader = Offset(100, 40);

void main() {
  late ScrollController controller;
  setUp(() => controller = ScrollController());
  tearDown(() => controller.dispose());

  Future<void> show(
    WidgetTester tester, {
    double length = 400,
    VoidCallback? onPressed,
  }) {
    return pumpScrollArea(
      tester,
      length: length,
      controller: controller,
      header: GestureDetector(
        key: const ValueKey('header'),
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: const SizedBox(
          height: 40,
          child: ColoredBox(color: _headerColor),
        ),
      ),
      content: const ColoredBox(color: _contentColor),
    );
  }

  testWidgets('the header is over the content, as wide as it, and the bar '
      'measures both', (tester) async {
    await show(tester);

    expect(tester.getRect(_header), const Rect.fromLTWH(40, 20, 189, 40));
    expect(
      tester.getRect(scrolledContent),
      const Rect.fromLTWH(40, 60, 189, 400),
    );
    expect(controller.position.maxScrollExtent, 240);
    expect(tester.getRect(scrollbarOf), const Rect.fromLTWH(229, 20, 11, 200));
  }, variant: onWindows);

  testWidgets('a content that only overflows with the header has a bar', (
    tester,
  ) async {
    await show(tester, length: 161);

    expect(controller.position.maxScrollExtent, 1);
    expect(tester.getSize(_header).width, 189);
  });

  testWidgets('the header narrows with the content in the frame in which it '
      'starts to overflow', (tester) async {
    await show(tester, length: 100);
    expect(tester.getSize(_header).width, 200);

    // One pump.
    await show(tester);

    expect(tester.getSize(_header).width, 189);
    expect(tester.getSize(scrolledContent).width, 189);
  });

  testWidgets(
    'the header stays while the content goes under it, and hides it',
    (tester) async {
      await show(tester);

      controller.jumpTo(100);
      await tester.pump();

      expect(tester.getRect(_header).top, 20);
      expect(tester.getRect(scrolledContent).top, -40);
      final photo = await capturePixels(tester);
      expect(photo.at(100, 20), _headerColor);
      expect(photo.at(100, 59), _headerColor);
      expect(photo.at(100, 60), _contentColor);
      expect(photo.at(100, 19), clayPalette(Tone.dark).bg);
    },
  );

  testWidgets('a press on the header does not go to what is under it', (
    tester,
  ) async {
    var presses = 0;
    await show(tester, onPressed: () => presses++);
    controller.jumpTo(100);
    await tester.pump();

    await tester.tapAt(_onHeader, kind: PointerDeviceKind.mouse);

    expect(presses, 1);
  });

  testWidgets('the wheel over the header scrolls what is below', (
    tester,
  ) async {
    await show(tester);

    await turnWheel(tester, _onHeader, const Offset(0, 50));

    expect(controller.offset, 50);
    expect(tester.getRect(_header).top, 20);
  }, variant: onWindows);

  testWidgets('two fingers over the header scroll what is below', (
    tester,
  ) async {
    await show(tester);
    controller.jumpTo(100);
    await tester.pump();

    await scrollWithTwoFingers(tester, _onHeader);
    await tester.pumpAndSettle();

    expect(controller.offset, lessThanOrEqualTo(40));
    expect(tester.getRect(_header).top, 20);
  }, variant: onWindows);
}
