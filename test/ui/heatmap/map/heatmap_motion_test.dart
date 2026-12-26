import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_motion.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

import '../../../support/heatmap/measured_heatmap.dart';

const TerminalMotion _times = TerminalMotion(isReduced: false);

// A Wednesday, a day of its week and one of another week.
final Day _open = Day(2026, 1, 14);
final Day _inside = Day(2026, 1, 15);
final Day _outside = Day(2026, 1, 7);

HeatmapCells _cells({Day? openDay}) {
  return HeatmapCells.of(
    measuredHeatmap(
      openDay: openDay ?? _open,
      choice: const HeatChoice(unit: HeatUnit.week),
    ),
  );
}

HeatmapMotion _entering(WidgetTester tester) {
  final motion = HeatmapMotion(tester);
  addTearDown(motion.dispose);
  return motion..follow(_cells(), _times);
}

/// One whose days are all in their place.
HeatmapMotion _entered(WidgetTester tester) {
  return _entering(tester)..entrance.finish();
}

Future<void> _wait(WidgetTester tester, int milliseconds) {
  return tester.pump(Duration(milliseconds: milliseconds));
}

void main() {
  final cells = _cells();

  HeatmapPose poseOf(HeatmapMotion motion, Day day) {
    return motion.poseOf(cells.cellOf(day), cells.placeOf(day));
  }

  void expectPose(HeatmapPose pose, {required double share, double? scale}) {
    expect(pose.share, moreOrLessEquals(share, epsilon: 1e-6));
    if (scale != null) {
      expect(pose.scale, moreOrLessEquals(scale, epsilon: 1e-6));
    }
  }

  testWidgets('the days come from nothing and 30% of their size, and the open '
      'one is seen whole', (tester) async {
    final motion = _entering(tester);
    await tester.pump();

    expectPose(poseOf(motion, _outside), share: 0, scale: 0.3);
    expectPose(poseOf(motion, _inside), share: 0, scale: 0.3);
    expectPose(poseOf(motion, _open), share: 1, scale: 0.3);
    motion.entrance.finish();
  });

  testWidgets('on the way, a day outside the stretch has half of what the '
      'others have', (tester) async {
    final motion = _entering(tester);
    await tester.pump();
    await _wait(tester, 80);
    final before = motion.entrance.at(cells.cellOf(_outside).column);
    final arrived = motion.entrance.at(cells.open.column);
    expect(arrived, inExclusiveRange(0, before));

    expectPose(
      poseOf(motion, _outside),
      share: before / 2,
      scale: 0.3 + 0.7 * before,
    );
    expectPose(
      poseOf(motion, _inside),
      share: arrived,
      scale: 0.3 + 0.7 * arrived,
    );
    expectPose(poseOf(motion, _open), share: 1, scale: 0.3 + 0.7 * arrived);
    motion.entrance.finish();
  });

  testWidgets('one that is lit goes from where the entrance has it to whole, '
      'at the size of the entrance', (tester) async {
    final motion = _entering(tester);
    await tester.pump();
    await _wait(tester, 40);
    final unlit = poseOf(motion, _outside);

    motion.glow.moveTo(cells.stretchOf(_outside), _times);
    await tester.pump();
    expect(poseOf(motion, _outside), unlit);

    await _wait(tester, 125);
    final arrived = motion.entrance.at(cells.cellOf(_outside).column);
    final light = Curves.ease.transform(0.5);
    expectPose(
      poseOf(motion, _outside),
      share: arrived / 2 + (1 - arrived / 2) * light,
      scale: 0.3 + 0.7 * arrived,
    );

    await _wait(tester, 125);
    expectPose(poseOf(motion, _outside), share: 1);
    expect(poseOf(motion, _outside).line, 1);
    motion.entrance.finish();
  });

  testWidgets('in their places, only the light changes them', (tester) async {
    final motion = _entered(tester);

    expect(poseOf(motion, _outside), (share: 0.5, line: 0, scale: 1));
    expect(poseOf(motion, _inside), (share: 1, line: 0, scale: 1));
    expect(poseOf(motion, _open), (share: 1, line: 0, scale: 1));
  });

  testWidgets('another day goes on with the entrance, and another year ends '
      'it', (tester) async {
    final motion = _entering(tester);
    await tester.pump();
    await _wait(tester, 100);
    final arrived = motion.entrance.at(5);
    expect(arrived, inExclusiveRange(0, 1));

    motion.follow(_cells(openDay: Day(2026, 5, 13)), _times);
    expect(motion.entrance.at(5), arrived);

    motion.follow(_cells(openDay: Day(2025, 5, 13)), _times);
    expect(motion.entrance.isOver, isTrue);
  });

  testWidgets('the mark blinks once every day is in its place, and only in '
      'the year of today', (tester) async {
    final motion = _entering(tester);
    final lit = <bool>[];
    await tester.pump();
    await _wait(tester, 1072);
    expect(motion.entrance.isOver, isTrue);
    motion.ofMark.addListener(() => lit.add(motion.isMarkLit));

    await _wait(tester, 590);
    expect(lit, isEmpty);
    await _wait(tester, 10);
    await _wait(tester, 600);
    expect(lit, [false, true]);

    motion.follow(_cells(openDay: Day(2025, 5, 13)), _times);
    await _wait(tester, 1200);
    expect(lit, [false, true]);
  });

  testWidgets('another day opened starts the blinking over, lit, and the same '
      'one does not', (tester) async {
    final motion = _entered(tester);
    final cells = _cells(openDay: measuredToday);
    await _wait(tester, 600);
    expect(motion.isMarkLit, isFalse);

    motion.follow(cells, _times);
    expect(motion.isMarkLit, isTrue);
    await _wait(tester, 590);
    expect(motion.isMarkLit, isTrue);
    await _wait(tester, 10);
    expect(motion.isMarkLit, isFalse);

    motion.follow(cells, _times);
    expect(motion.isMarkLit, isFalse);
  });

  testWidgets('motion reduced in the middle ends the entrance', (tester) async {
    final motion = _entering(tester);
    await tester.pump();
    await _wait(tester, 100);
    expect(motion.entrance.isOver, isFalse);

    motion.follow(cells, const TerminalMotion(isReduced: true));

    expect(motion.entrance.isOver, isTrue);
  });
}
