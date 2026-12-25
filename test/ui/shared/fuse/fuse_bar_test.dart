import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pump/pump_fuse.dart';
import '../../../support/tasks/sample_task.dart';

final _colors = clayPalette(Tone.dark);

void main() {
  testWidgets('it is as long as what is left, with the spark over its tip', (
    tester,
  ) async {
    await pumpFuse(tester, fuseAt(9, 45));

    expect(tester.getRect(fuseLine), const Rect.fromLTWH(20, 20, 105, 2));
    expect(fuseColor(tester, fuseLine), _colors.hot);
    expect(tester.getRect(fuseSpark), const Rect.fromLTWH(123, 19, 4, 4));
  });

  testWidgets('another moment changes its length at once', (tester) async {
    await pumpFuse(tester, fuseAt(9, 0));
    expect(tester.getSize(fuseLine).width, fuseWidth);

    await pumpFuse(tester, fuseAt(9, 30));

    expect(tester.getSize(fuseLine).width, fuseWidth / 2);
  });

  testWidgets('the fuse of a day to come is whole, with no spark', (
    tester,
  ) async {
    final task = sampleTask().copyWith(priority: TaskPriority.extreme);
    await pumpFuse(tester, Fuse.of(task, now: DateTime(2026, 12, 23, 12))!);

    expect(tester.getSize(fuseLine), const Size(fuseWidth, 2));
    expect(fuseSpark, findsNothing);
  });

  testWidgets('the fuse of a deadline that is gone has no length', (
    tester,
  ) async {
    await pumpFuse(tester, fuseAt(10, 1));

    expect(tester.getSize(fuseLine).width, 0);
    expect(fuseSpark, findsNothing);
  });

  for (final pixelRatio in [1.25, 1.5]) {
    testWidgets('it falls on whole pixels at $pixelRatio', (tester) async {
      await pumpFuse(tester, fuseAt(9, 47), pixelRatio: pixelRatio);

      expectWholePixels([
        tester.getRect(fuseLine),
        tester.getRect(fuseSpark),
      ], pixelRatio);
    });
  }
}
