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
  bool? isExpanded,
  bool isFocusable = true,
  bool hasInitialFocus = false,
  bool hasFocusRing = true,
  FocusNode? focusNode,
  double cornerRadius = 3,
  bool isLink = false,
  bool Function(Offset local)? isInside,
}) {
  return Pressable(
    onPressed: onPressed,
    semanticLabel: 'modo',
    isToggled: isToggled,
    isExpanded: isExpanded,
    isFocusable: isFocusable,
    hasInitialFocus: hasInitialFocus,
    hasFocusRing: hasFocusRing,
    focusNode: focusNode,
    cornerRadius: cornerRadius,
    isLink: isLink,
    isInside: isInside,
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

void _ignore() {}
