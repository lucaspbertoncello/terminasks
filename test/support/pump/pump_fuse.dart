import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/shared/fuse/fuse_bar.dart';

import '../tasks/sample_task.dart';
import 'pump_themed.dart';

/// The width that [pumpFuse] gives to a fuse.
const double fuseWidth = 418;

/// The line of the fuse on the screen.
final Finder fuseLine = find.byKey(const ValueKey('fuse'));

/// The spark at the tip of [fuseLine].
final Finder fuseSpark = find.byKey(const ValueKey('spark'));

/// The color that fills [part], the line or the spark.
Color fuseColor(WidgetTester tester, Finder part) {
  return tester.widget<ColoredBox>(part).color;
}

/// The fuse, at [hour] and [minute] of 24/12/2026, of a task of that day from
/// 09:00 to 10:00.
Fuse fuseAt(int hour, int minute) {
  final task = sampleTask().copyWith(
    priority: TaskPriority.extreme,
    startTime: () => ClockTime(9, 0),
    endTime: ClockTime(10, 0),
  );
  return Fuse.of(task, now: DateTime(2026, 12, 24, hour, minute)) ??
      (throw StateError('This task has no fuse'));
}

/// Shows the bar of [fuse] 20 px away from the corner of the screen.
Future<void> pumpFuse(
  WidgetTester tester,
  Fuse fuse, {
  double pixelRatio = 1,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    Stack(
      children: [
        Positioned(
          left: 20,
          top: 20,
          width: fuseWidth,
          child: FuseBar(fuse: fuse),
        ),
      ],
    ),
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
}
