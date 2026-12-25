import 'dart:ui' show CheckedState;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_themed.dart';

Widget _pressable({
  VoidCallback? onPressed,
  bool? isChosen,
  MouseCursor disabledCursor = SystemMouseCursors.basic,
}) {
  return Align(
    alignment: Alignment.topLeft,
    child: Pressable(
      onPressed: onPressed,
      semanticLabel: 'uma',
      isChosen: isChosen,
      disabledCursor: disabledCursor,
      builder: (_, _) => const SizedBox(width: 40, height: 40),
    ),
  );
}

void main() {
  for (final (isChosen, checked) in [
    (true, CheckedState.isTrue),
    (false, CheckedState.isFalse),
  ]) {
    testWidgets('with isChosen $isChosen it is heard as one of a group, '
        'and not as a button', (tester) async {
      await pumpThemed(
        tester,
        _pressable(onPressed: () {}, isChosen: isChosen),
      );

      final flags = find.semantics
          .byLabel('uma')
          .evaluate()
          .single
          .getSemanticsData()
          .flagsCollection;

      expect(flags.isInMutuallyExclusiveGroup, isTrue);
      expect(flags.isChecked, checked);
      expect(flags.isButton, isFalse);
    }, variant: onWindows);
  }

  testWidgets('disabledCursor is over it only while it is disabled', (
    tester,
  ) async {
    final tracker = RendererBinding.instance.mouseTracker;
    Widget forbidding({VoidCallback? onPressed}) => _pressable(
      onPressed: onPressed,
      disabledCursor: SystemMouseCursors.forbidden,
    );
    await pumpThemed(tester, forbidding());

    await (await addMouse(tester)).moveTo(const Offset(20, 20));
    await tester.pump();
    expect(tracker.debugDeviceActiveCursor(1), SystemMouseCursors.forbidden);

    await pumpThemed(tester, forbidding(onPressed: () {}));
    await tester.pump();
    expect(tracker.debugDeviceActiveCursor(1), SystemMouseCursors.click);
  });
}
