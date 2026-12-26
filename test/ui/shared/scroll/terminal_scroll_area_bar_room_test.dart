import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';

import '../../../support/pump/pump_scroll_area.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  for (final axis in Axis.values) {
    testWidgets('the room of the bar can be there also without the bar, along '
        '${axis.name}', (tester) async {
      await pumpScrollArea(tester, length: 100, axis: axis, keepsBarRoom: true);

      final size = tester.getSize(scrolledContent);
      expect(axis == Axis.vertical ? size.width : size.height, 189);
      expect(tester.getSize(scrollbarOf).isEmpty, isTrue);

      await pumpScrollArea(tester, length: 400, axis: axis, keepsBarRoom: true);

      final long = tester.getSize(scrolledContent);
      expect(axis == Axis.vertical ? long.width : long.height, 189);
      expect(
        tester.getRect(scrollbarOf),
        axis == Axis.vertical
            ? const Rect.fromLTWH(229, 20, 11, 200)
            : const Rect.fromLTWH(40, 209, 200, 11),
      );
    });
  }

  testWidgets('the content is measured in the room that is left to it', (
    tester,
  ) async {
    await pumpThemed(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 200,
          height: 100,
          child: TerminalScrollArea(
            keepsBarRoom: true,
            child: Text('a' * 22, style: const TextStyle(fontSize: 15)),
          ),
        ),
      ),
    );
    final area = find.byType(TerminalScrollArea);
    // 22 letters of 9 px: one line of 198 px, or two in 189.
    expect(tester.getSize(find.byType(Text)).height, 48);
    expect(tester.getSize(area).height, 100);
    expect(
      tester.renderObject<RenderBox>(area).getMaxIntrinsicWidth(100),
      moreOrLessEquals(209, epsilon: 0.01),
    );
  });
}
