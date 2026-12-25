import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/motion/before_frame.dart';

import '../../../support/platform/window_visibility.dart';

void main() {
  late int runs;
  late BeforeFrame before;

  setUp(() {
    runs = 0;
    before = BeforeFrame(() => runs++);
  });

  testWidgets('it runs once before the next frame, however many times it is '
      'asked for', (tester) async {
    before
      ..ask()
      ..ask();
    expect(runs, 0);

    await tester.pump();
    expect(runs, 1);
    await tester.pump();
    expect(runs, 1);

    before.ask();
    await tester.pump();
    expect(runs, 2);
  });

  testWidgets('it runs at once while the frame is being built, and not again', (
    tester,
  ) async {
    var runsInBuild = 0;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          before.ask();
          runsInBuild = runs;
          return const SizedBox();
        },
      ),
    );
    await tester.pump();

    expect(runsInBuild, 1);
    expect(runs, 1);
  });

  testWidgets('it runs at once while the window is hidden, and not again when '
      'it is back', (tester) async {
    before.ask();
    hideWindow(tester);
    before.ask();
    expect(runs, 1);

    showWindow(tester);
    await tester.pump();
    expect(runs, 1);
  });

  testWidgets('it does not run after it is cancelled', (tester) async {
    before
      ..ask()
      ..cancel();

    await tester.pump();
    expect(runs, 0);
  });
}
