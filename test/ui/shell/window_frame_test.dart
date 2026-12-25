import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/fakes/fake_app_window.dart';
import '../../support/pixels/ground_of.dart';

const Key _body = ValueKey('body');
const Key _footer = ValueKey('footer');

void main() {
  testWidgets('the body takes what the bar at the top and the footer leave', (
    tester,
  ) async {
    await pumpInWindow(
      tester,
      const WindowFrame(
        body: SizedBox(key: _body),
        footer: SizedBox(key: _footer, height: 34),
      ),
    );

    expect(
      tester.getRect(find.byKey(const ValueKey('titleBar'))),
      const Rect.fromLTWH(0, 0, 1920, 41),
    );
    expect(
      tester.getRect(find.byKey(_body)),
      const Rect.fromLTWH(0, 41, 1920, 1005),
    );
    expect(tester.getRect(find.byKey(_footer)).bottom, 1080);
  });

  testWidgets('without a footer the body goes down to the end', (tester) async {
    await pumpInWindow(tester, const WindowFrame(body: SizedBox(key: _body)));

    expect(
      tester.getRect(find.byKey(_body)),
      const Rect.fromLTWH(0, 41, 1920, 1039),
    );
  });

  for (final tone in Tone.values) {
    testWidgets('paints the ground behind the body, in ${tone.code}', (
      tester,
    ) async {
      await pumpInWindow(
        tester,
        const WindowFrame(body: SizedBox()),
        tone: tone,
      );

      expect(
        groundOf(tester, find.byKey(const ValueKey('ground'))),
        clayPalette(tone).bg,
      );
    });
  }

  testWidgets('the edges that resize come over the bar, and the body under '
      'them is still pressed', (tester) async {
    var presses = 0;
    final window = await pumpInWindow(
      tester,
      WindowFrame(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => presses++,
        ),
      ),
    );

    await tester.dragFrom(
      const Offset(960, 3),
      const Offset(0, 60),
      kind: PointerDeviceKind.mouse,
    );
    await tester.tapAt(const Offset(960, 540), kind: PointerDeviceKind.mouse);
    await tester.pump(kDoubleTapTimeout);

    expect(window.calls, ['startResizing top']);
    expect(presses, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
