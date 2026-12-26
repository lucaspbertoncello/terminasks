import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/startup/startup_failure_screen.dart';

import '../../support/input/click_on.dart';
import '../../support/input/focused_name.dart';
import '../../support/input/press_tab.dart';
import '../../support/pump/pump_failure_copies.dart';
import '../../support/pump/pump_themed.dart';

const List<String> _labels = [
  'tentar de novo',
  'restaurar uma cópia',
  'fechar',
];

/// Shows the screen with the way to the copies. Gives the buttons that were
/// pressed, in order.
Future<List<String>> _pump(
  WidgetTester tester, {
  String reason = 'o arquivo está estragado',
  Size physicalSize = const Size(1920, 1080),
}) async {
  final pressed = <String>[];
  await pumpThemed(
    tester,
    StartupFailureScreen(
      location: '/home/someone/terminasks/terminasks.sqlite',
      reason: reason,
      isLoading: false,
      onRetry: () => pressed.add(_labels[0]),
      onRestore: () => pressed.add(_labels[1]),
      onClose: () => pressed.add(_labels[2]),
    ),
    physicalSize: physicalSize,
  );
  return pressed;
}

void main() {
  testWidgets('the way to the copies is between the other two, and each button '
      'does its own', (tester) async {
    final pressed = await _pump(tester);

    final boxes = [
      for (final label in _labels) tester.getRect(failureButton(label)),
    ];
    expect(boxes[1].left - boxes[0].right, 9);
    expect(boxes[2].left - boxes[1].right, 9);
    expect({for (final box in boxes) (box.top, box.bottom)}, hasLength(1));

    for (final label in _labels) {
      await clickOn(tester, failureButton(label));
    }
    expect(pressed, _labels);
  });

  testWidgets('the focus begins in trying again, and Tab goes through the '
      'three', (tester) async {
    await _pump(tester);

    final reached = [focusedName()];
    for (var press = 0; press < 2; press++) {
      await pressTab(tester);
      reached.add(focusedName());
    }

    expect(reached, _labels);
  });

  testWidgets('in the smallest window the three are in one line, inside the '
      'window, under a long reason', (tester) async {
    // Without the bar at the top.
    const window = Size(980, 599);
    await _pump(
      tester,
      reason: 'erro inesperado: ${'uma explicação comprida ' * 40}',
      physicalSize: window,
    );

    final boxes = [
      for (final label in _labels) tester.getRect(failureButton(label)),
    ];
    expect({for (final box in boxes) box.top}, hasLength(1));
    for (final box in boxes) {
      expect((Offset.zero & window).expandToInclude(box), Offset.zero & window);
    }
  });
}
