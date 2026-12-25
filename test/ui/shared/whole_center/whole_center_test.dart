import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/whole_center/whole_center.dart';

import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pump/pump_themed.dart';

const Key _child = ValueKey('child');

/// A child of [size] in the middle of a room of 101 × 51.
Widget _centered(Size size, {BoxConstraints limits = const BoxConstraints()}) {
  return Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 101,
      height: 51,
      child: WholeCenter(
        limits: limits,
        child: SizedBox.fromSize(key: _child, size: size),
      ),
    ),
  );
}

void main() {
  testWidgets('what is left over goes half to each side, on a whole pixel', (
    tester,
  ) async {
    await pumpThemed(tester, _centered(const Size(20, 10)));

    // 40.5 and 20.5 before the rounding.
    expect(
      tester.getRect(find.byKey(_child)),
      const Rect.fromLTWH(41, 21, 20, 10),
    );
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('it starts on a whole pixel at $pixelRatio', (tester) async {
      await pumpThemed(
        tester,
        _centered(const Size(20, 10)),
        pixelRatio: pixelRatio,
      );

      expectWholePixels([
        tester.getTopLeft(find.byKey(_child)) & Size.zero,
      ], pixelRatio);
    });
  }

  testWidgets('with no limits, the child is at most as large as the room', (
    tester,
  ) async {
    await pumpThemed(tester, _centered(const Size(300, 300)));

    expect(
      tester.getRect(find.byKey(_child)),
      const Rect.fromLTWH(0, 0, 101, 51),
    );
  });

  testWidgets('the limits hold the child, and new ones place it again', (
    tester,
  ) async {
    const size = Size(300, 10);
    await pumpThemed(
      tester,
      _centered(size, limits: const BoxConstraints(maxWidth: 61)),
    );
    expect(
      tester.getRect(find.byKey(_child)),
      const Rect.fromLTWH(20, 21, 61, 10),
    );

    await pumpThemed(
      tester,
      _centered(size, limits: const BoxConstraints(maxWidth: 41)),
    );
    expect(
      tester.getRect(find.byKey(_child)),
      const Rect.fromLTWH(30, 21, 41, 10),
    );
  });
}
