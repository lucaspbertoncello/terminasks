import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/window/title_bar.dart';

import '../../support/fakes/fake_app_window.dart';
import '../../support/oracle/layout_expectations.dart';
import '../../support/platform/on_windows.dart';

const Widget _content = SizedBox.expand();

void main() {
  testWidgets('the content goes from 2 characters after the brand to 16 px '
      'before the buttons', (tester) async {
    await pumpInWindow(tester, const TitleBar(content: _content));

    expect(
      tester.getRect(find.byWidget(_content)),
      const Rect.fromLTRB(156, 0, 1766, 40),
    );
  }, variant: onWindows);

  testWidgets(
    'on the Mac the content ends 16 px before the side of the window',
    (tester) async {
      await pumpInWindow(tester, const TitleBar(content: _content));

      expect(
        tester.getRect(find.byWidget(_content)),
        const Rect.fromLTRB(218, 0, 1904, 40),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('the content is on whole pixels on a screen at $pixelRatio', (
      tester,
    ) async {
      await pumpInWindow(
        tester,
        const TitleBar(content: _content),
        pixelRatio: pixelRatio,
      );

      expectWholePixels([tester.getRect(find.byWidget(_content))], pixelRatio);
    });
  }

  testWidgets('what the content leaves empty still moves the window, and its '
      'buttons are heard at once', (tester) async {
    var presses = 0;
    final window = await pumpInWindow(
      tester,
      TitleBar(
        content: Row(
          children: [
            Pressable(
              onPressed: () => presses++,
              semanticLabel: 'a',
              builder: (_, _) => const SizedBox.square(dimension: 40),
            ),
          ],
        ),
      ),
    );

    await tester.tapAt(const Offset(170, 20), kind: PointerDeviceKind.mouse);
    expect(presses, 1);
    expect(window.calls, isEmpty);

    await tester.dragFrom(
      const Offset(960, 20),
      const Offset(30, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(kDoubleTapMinTime);
    expect(window.calls, ['startDragging']);
  });
}
