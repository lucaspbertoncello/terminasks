import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';

import 'pump_themed.dart';

/// The size of what [testPressable] draws.
const Size testPressableSize = Size(120, 40);

/// The first pressable on the screen.
final Finder firstPressable = find.byType(Pressable).first;

/// A pressable named `modo` whose drawing says `escuro`, and that writes down
/// in [seen] the states given to it.
Pressable testPressable({
  VoidCallback? onPressed = _ignore,
  List<Set<WidgetState>>? seen,
  bool? isToggled,
  bool isFocusable = true,
  bool hasInitialFocus = false,
  double cornerRadius = 3,
}) {
  return Pressable(
    onPressed: onPressed,
    semanticLabel: 'modo',
    isToggled: isToggled,
    isFocusable: isFocusable,
    hasInitialFocus: hasInitialFocus,
    cornerRadius: cornerRadius,
    builder: (_, states) {
      seen?.add(states);
      // The text takes only the middle: nothing is drawn in the corners.
      return SizedBox.fromSize(
        size: testPressableSize,
        child: const Center(child: Text('escuro')),
      );
    },
  );
}

/// Shows [children] one below the other, in the middle of the screen.
Future<void> pumpPressables(
  WidgetTester tester,
  List<Widget> children, {
  Tone tone = Tone.dark,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
  );
}

/// Moves the focus with Tab, until the ring is drawn.
Future<void> pressTab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
}

/// A mouse that is over the corner of the screen, away from everything.
Future<TestGesture> addMouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
    pointer: 1,
  );
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

void _ignore() {}
