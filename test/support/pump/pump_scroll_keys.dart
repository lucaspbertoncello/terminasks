import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/scroll/scroll_keys.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

import 'pump_scroll_area.dart';

/// An area whose keys scroll it: who scrolls it, and what was answered to each
/// key that was heard.
typedef KeyedArea = ({ScrollController controller, List<bool> answers});

/// Shows an area of 200 with 2000 in it, scrolled by the keys that reach it.
Future<KeyedArea> pumpScrollKeys(
  WidgetTester tester, {
  bool takesSpace = false,
  bool isReduced = false,
  double pixelRatio = 1,
}) async {
  final answers = <bool>[];
  final controller = ScrollController();
  addTearDown(controller.dispose);
  final keys = ScrollKeys(controller);
  await pumpScrollArea(
    tester,
    length: 2000,
    controller: controller,
    pixelRatio: pixelRatio,
    content: Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        final isUsed = keys.handle(
          event,
          motion: TerminalMotion(isReduced: isReduced),
          isShift: HardwareKeyboard.instance.isShiftPressed,
          takesSpace: takesSpace,
        );
        answers.add(isUsed);
        return isUsed ? KeyEventResult.handled : KeyEventResult.ignored;
      },
      child: const SizedBox.expand(),
    ),
  );
  await tester.pump();
  return (controller: controller, answers: answers);
}

/// Presses [key] and waits for the area to rest.
Future<void> pressAndRest(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}
