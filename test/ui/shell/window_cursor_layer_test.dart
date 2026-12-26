import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shell/window_cursor_layer.dart';
import 'package:terminasks/ui/shell/window_cursor_provider.dart';

import '../../support/input/add_mouse.dart';
import '../../support/input/cursor_of_mouse.dart';
import '../../support/input/turn_wheel.dart';
import '../../support/pump/pump_themed.dart';

/// Shows, under the layer, something that scrolls with a mouse of its own, and
/// puts the mouse there. Gives what scrolls it.
Future<ScrollController> _pumpLayer(WidgetTester tester) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  await pumpThemed(
    tester,
    ProviderScope(
      child: WindowCursorLayer(
        child: SingleChildScrollView(
          controller: controller,
          child: const MouseRegion(
            cursor: SystemMouseCursors.click,
            child: SizedBox(width: 1920, height: 4000),
          ),
        ),
      ),
    ),
  );
  final mouse = await addMouse(tester);
  await mouse.moveTo(const Offset(900, 500));
  await tester.pump();
  return controller;
}

void main() {
  testWidgets(
    'the mouse that is held is the one of every part, until it is let '
    'go',
    (tester) async {
      await _pumpLayer(tester);
      final cursor = tester.container().read(windowCursorProvider.notifier);
      expect(cursorOfMouse(), SystemMouseCursors.click);

      cursor.hold(SystemMouseCursors.resizeUpDown);
      await tester.pump();
      expect(cursorOfMouse(), SystemMouseCursors.resizeUpDown);

      cursor.release();
      await tester.pump();
      expect(cursorOfMouse(), SystemMouseCursors.click);
    },
  );

  testWidgets('the wheel still gets to what is below', (tester) async {
    final controller = await _pumpLayer(tester);
    tester
        .container()
        .read(windowCursorProvider.notifier)
        .hold(SystemMouseCursors.grabbing);
    await tester.pump();
    expect(cursorOfMouse(), SystemMouseCursors.grabbing);

    await turnWheel(tester, const Offset(900, 500), const Offset(0, 120));

    expect(controller.offset, 120);
  });
}
