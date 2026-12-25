import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/sample_task.dart';

final _colors = clayPalette(Tone.dark);

void main() {
  testWidgets('the fuse and its spark end above the border', (tester) async {
    await pumpCards(tester, [measuredCard('essay')]);

    // The card is 127 px high, and the tip is at 1 + 7 + 60% of 418.
    final photo = await capturePixels(tester);
    final spark = photo.column(260).sublist(122, 128);
    expect(spark, [
      _colors.bg2,
      _colors.spark,
      _colors.spark,
      _colors.spark,
      _colors.line,
      _colors.bg,
    ]);
    expect(photo.column(100).sublist(122, 128), [
      _colors.bg2,
      _colors.bg2,
      _colors.hot,
      _colors.hot,
      _colors.line,
      _colors.bg,
    ]);
    expect(photo.at(7, 125), _colors.bg2);
    expect(photo.at(8, 125), _colors.hot);
  });

  testWidgets('only an open extreme has a fuse', (tester) async {
    final extreme = sampleTask().copyWith(priority: TaskPriority.extreme);
    for (final (task, matcher) in [
      (extreme, findsOneWidget),
      (sampleTask(), findsNothing),
      (extreme.copyWith(status: TaskStatus.done), findsNothing),
    ]) {
      await pumpCards(tester, [testCard(task)]);

      expect(cardPart('t1', 'fuse'), matcher);
    }
  });
}
