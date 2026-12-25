import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/shared/popover/popover_close.dart';

import '../../../support/pump/pump_popover.dart';
import '../../../support/pump/pump_themed.dart';

const Key _panelKey = ValueKey('panel');

void main() {
  testWidgets('a closed list never asks to close', (tester) async {
    final reasons = <PopoverClose>[];
    await _pumpAlone(tester, isOpen: false, onClose: reasons.add);

    await _clickOutside(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _resizeWindow(tester);

    expect(reasons, isEmpty);
  });

  testWidgets('a list that is open from the start asks to close with a click '
      'outside, with Esc and with a new size of the window, and says which', (
    tester,
  ) async {
    final reasons = <PopoverClose>[];
    await _pumpAlone(tester, isOpen: true, onClose: reasons.add);

    await _clickOutside(tester);
    expect(reasons, [PopoverClose.outside]);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(reasons.skip(1), [PopoverClose.escape]);

    await _resizeWindow(tester);
    expect(reasons.skip(2), [PopoverClose.resize]);
  });

  testWidgets('it opens 4 px below its owner when no gap is given', (
    tester,
  ) async {
    await _pumpAlone(tester, isOpen: true, onClose: (_) {});
    await tester.pumpAndSettle();

    expect(
      tester.getRect(find.byKey(_panelKey)).top,
      popoverOwnerAt.bottom + 4,
    );
  });
}

/// Shows a list with only what it asks for, whose owner hears [onClose] and
/// leaves the list as it is.
Future<void> _pumpAlone(
  WidgetTester tester, {
  required bool isOpen,
  required ValueChanged<PopoverClose> onClose,
}) {
  return pumpThemed(
    tester,
    ColoredBox(
      // A click is only heard over something painted.
      color: const Color(0xFF000000),
      child: Stack(
        children: [
          Positioned.fromRect(
            rect: popoverOwnerAt,
            child: Popover(
              isOpen: isOpen,
              onClose: onClose,
              panelKey: _panelKey,
              builder: (_) => const Text('casa'),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> _clickOutside(WidgetTester tester) {
  return tester.tapAt(const Offset(700, 500), kind: PointerDeviceKind.mouse);
}

Future<void> _resizeWindow(WidgetTester tester) {
  tester.view.physicalSize = const Size(990, 600);
  return tester.pump();
}
