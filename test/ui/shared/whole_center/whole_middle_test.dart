import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/whole_center/whole_middle.dart';

import '../../../support/pump/pump_themed.dart';

const Key _child = ValueKey('child');

Future<void> _pump(
  WidgetTester tester, {
  required Widget Function(Widget middle) around,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: around(
        const WholeMiddle(child: SizedBox(key: _child, height: 20)),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}

void main() {
  testWidgets('the child has the whole width and the middle of the height, on '
      'a whole pixel', (tester) async {
    await _pump(
      tester,
      around: (middle) => SizedBox(width: 100, height: 24, child: middle),
      pixelRatio: 1.25,
    );

    // 2 px above would be 2.5 physical ones.
    final rect = tester.getRect(find.byKey(_child));
    expect(rect.top, moreOrLessEquals(2.4));
    expect((rect.left, rect.width, rect.height), (0, 100, 20));
    expect(tester.getSize(find.byType(WholeMiddle)), const Size(100, 24));
  });

  testWidgets('it tells its size before it is drawn', (tester) async {
    await _pump(tester, around: (middle) => middle);

    final box = tester.renderObject<RenderBox>(find.byType(WholeMiddle));
    expect(
      box.getDryLayout(const BoxConstraints.tightFor(width: 100)),
      const Size(100, 20),
    );
    expect(
      box.getDryLayout(const BoxConstraints.tightFor(width: 100, height: 24)),
      const Size(100, 24),
    );
  });

  testWidgets('it asks for the height of its child', (tester) async {
    await _pump(
      tester,
      around: (middle) =>
          SizedBox(width: 100, child: IntrinsicHeight(child: middle)),
    );

    expect(tester.getSize(find.byType(WholeMiddle)), const Size(100, 20));
    expect(tester.getRect(find.byKey(_child)).top, 0);
  });
}
