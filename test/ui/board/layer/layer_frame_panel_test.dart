import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/layer_frame.dart';

import '../../../support/pixels/opacity_around.dart';
import '../../../support/pump/pump_themed.dart';

const Duration _time = Duration(milliseconds: 260);
const Curve _glide = Cubic(0.16, 1, 0.3, 1);
final Finder _box = find.byKey(const ValueKey('box'));

Future<void> _pump(
  WidgetTester tester, {
  KeyEventResult Function(KeyEvent event)? onKey,
  VoidCallback? onClose,
}) {
  return pumpThemed(
    tester,
    LayerFrame.panel(
      onClose: onClose ?? () {},
      onKey: onKey,
      child: const Center(
        child: SizedBox.square(key: ValueKey('box'), dimension: 100),
      ),
    ),
  );
}

void main() {
  testWidgets('the box of a panel comes from 8 px below, in 260 ms', (
    tester,
  ) async {
    // The box grows as it comes, around the middle of the window.
    const rest = 540.0;
    await _pump(tester);
    expect(tester.getCenter(_box).dy, rest + 8);
    expect(opacityAround(tester, _box), 0);

    await tester.pump(_time * 0.5);
    final half = _glide.transform(0.5);
    expect(tester.getCenter(_box).dy, closeTo(rest + 8 * (1 - half), 0.001));
    expect(opacityAround(tester, _box), closeTo(half, 0.001));
    await tester.pump(_time * 0.5 - const Duration(milliseconds: 10));
    expect(opacityAround(tester, _box), lessThan(1));
    await tester.pump(const Duration(milliseconds: 10));
    expect(tester.getCenter(_box).dy, rest);
    expect(opacityAround(tester, _box), 1);
  });

  testWidgets('with nobody to hear the other keys, it takes none, and Esc '
      'closes it', (tester) async {
    var closes = 0;
    await _pump(tester, onClose: () => closes++);
    await tester.pumpAndSettle();

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.keyQ), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);

    expect(closes, 1);
  });

  testWidgets('the keys that nobody in the box took go to onKey', (
    tester,
  ) async {
    final heard = <LogicalKeyboardKey>[];
    await _pump(
      tester,
      onKey: (event) {
        heard.add(event.logicalKey);
        return KeyEventResult.handled;
      },
    );
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyQ);

    expect(heard, contains(LogicalKeyboardKey.keyQ));
  });
}
