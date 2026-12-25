import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shell/window_frame.dart';

import '../../support/fakes/fake_app_window.dart';
import '../../support/platform/on_windows.dart';

void main() {
  testWidgets('the layers fill the window over the bars, the last one on top, '
      'and the edges that resize come over them', (tester) async {
    final pressed = <String>[];
    Widget layer(String name) => GestureDetector(
      key: ValueKey(name),
      behavior: HitTestBehavior.opaque,
      onTap: () => pressed.add(name),
    );
    final window = await pumpInWindow(
      tester,
      WindowFrame(
        body: layer('body'),
        footer: const SizedBox(height: 34),
        layers: [layer('lower'), layer('upper')],
      ),
    );

    for (final name in ['lower', 'upper']) {
      expect(
        tester.getRect(find.byKey(ValueKey(name))),
        const Rect.fromLTWH(0, 0, 1920, 1080),
      );
    }
    for (final place in const [
      Offset(960, 20),
      Offset(960, 540),
      Offset(960, 1070),
    ]) {
      await tester.tapAt(place, kind: PointerDeviceKind.mouse);
    }
    await tester.dragFrom(
      const Offset(960, 3),
      const Offset(0, 60),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(kDoubleTapTimeout);

    expect(pressed, ['upper', 'upper', 'upper']);
    expect(window.calls, ['startResizing top']);
  }, variant: onWindows);
}
