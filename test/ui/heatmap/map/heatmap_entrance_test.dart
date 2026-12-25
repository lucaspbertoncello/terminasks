import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_entrance.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

import '../../../support/heatmap/coming_days.dart';

const TerminalMotion _motion = TerminalMotion(isReduced: false);
const int _columns = 53;

final double _half = arrivedAfter(250);

HeatmapEntrance _entrance(WidgetTester tester) {
  final entrance = HeatmapEntrance(tester);
  addTearDown(entrance.dispose);
  return entrance;
}

Future<void> _wait(WidgetTester tester, int milliseconds) {
  return tester.pump(Duration(milliseconds: milliseconds));
}

void main() {
  testWidgets('the first week comes in at once, in 500 ms', (tester) async {
    final entrance = _entrance(tester)..start(_columns, _motion);
    await tester.pump();
    expect(entrance.isOver, isFalse);
    expect(entrance.at(0), 0);

    await _wait(tester, 250);
    expect(entrance.at(0), moreOrLessEquals(_half));
    await _wait(tester, 240);
    expect(entrance.at(0), lessThan(1));
    await _wait(tester, 10);
    expect(entrance.at(0), 1);
    entrance.finish();
  });

  testWidgets('each week starts 11 ms after the one before, and the last one '
      'ends it', (tester) async {
    final entrance = _entrance(tester)..start(_columns, _motion);
    await tester.pump();

    await _wait(tester, 11);
    expect(entrance.at(1), 0);
    await _wait(tester, 250);
    expect(entrance.at(1), moreOrLessEquals(_half));
    await _wait(tester, 311);
    expect(entrance.at(52), 0);
    await _wait(tester, 250);
    expect(entrance.at(52), moreOrLessEquals(_half));
    await _wait(tester, 240);
    expect(entrance.at(52), lessThan(1));
    expect(entrance.isOver, isFalse);
    await _wait(tester, 10);
    expect(entrance.at(52), 1);
    expect(entrance.isOver, isTrue);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('it tells each of its frames, also the last one', (tester) async {
    final entrance = _entrance(tester);
    final told = <bool>[];
    entrance
      ..addListener(() => told.add(entrance.isOver))
      ..start(_columns, _motion);

    await tester.pump();
    await _wait(tester, 100);
    await _wait(tester, 972);
    await _wait(tester, 100);

    expect(told, [false, false, true]);
  });

  testWidgets('before it starts, every week is in its place', (tester) async {
    final entrance = _entrance(tester);

    expect(entrance.isOver, isTrue);
    expect(entrance.at(52), 1);
  });

  testWidgets('finished, every week is in its place at once', (tester) async {
    final entrance = _entrance(tester)..start(_columns, _motion);
    await tester.pump();
    await _wait(tester, 100);
    var told = 0;
    entrance
      ..addListener(() => told++)
      ..finish()
      ..finish();

    expect(entrance.isOver, isTrue);
    expect(entrance.at(52), 1);
    expect(told, 1);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('with motion reduced, it does not start', (tester) async {
    final entrance = _entrance(tester)
      ..start(_columns, const TerminalMotion(isReduced: true));

    expect(entrance.isOver, isTrue);
    expect(entrance.at(52), 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
