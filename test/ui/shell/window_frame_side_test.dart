import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shell/window_frame.dart';

import '../../support/fakes/fake_app_window.dart';

void main() {
  testWidgets('the side goes at the right of the body and over it, as high as '
      'it is, and under the layers', (tester) async {
    final pressed = <String>[];
    Widget part(String name, {double? width}) => GestureDetector(
      key: ValueKey(name),
      behavior: HitTestBehavior.opaque,
      onTap: () => pressed.add(name),
      child: SizedBox(width: width, height: double.infinity),
    );
    await pumpInWindow(
      tester,
      WindowFrame(
        body: part('body'),
        side: part('side', width: 480),
        footer: const SizedBox(height: 34),
        layers: [
          Align(
            alignment: Alignment.topRight,
            child: SizedBox(height: 540, child: part('layer', width: 100)),
          ),
        ],
      ),
    );

    Rect placeOf(String name) => tester.getRect(find.byKey(ValueKey(name)));
    expect(placeOf('body'), const Rect.fromLTWH(0, 41, 1920, 1005));
    expect(placeOf('side'), const Rect.fromLTWH(1440, 41, 480, 1005));
    for (final place in const [
      Offset(1430, 700),
      Offset(1450, 700),
      Offset(1910, 200),
    ]) {
      await tester.tapAt(place, kind: PointerDeviceKind.mouse);
    }
    await tester.pump(kDoubleTapTimeout);
    expect(pressed, ['body', 'side', 'layer']);
  });
}
