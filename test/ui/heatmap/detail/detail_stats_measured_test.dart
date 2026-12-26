import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/look/heatmap_state.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_heatmap_detail.dart';

// The room of the summary in the window of 1120 px, high enough to show it all.
const Size _mediumRoom = Size(1086, 545);

// Whether the small text of the number at [index] is below it.
bool _isBelow(WidgetTester tester, int index) {
  final value = tester.getRect(detailPart('stat:$index', 'value'));
  final note = tester.getRect(detailPart('stat:$index', 'note'));
  return note.top == value.top + 24;
}

// What `heatmap_look.json` does not measure, since it is below what is seen:
// these numbers come from its parts around it.
void main() {
  testWidgets('in a medium window, the small text of the best day and of the '
      'streak is below', (tester) async {
    await pumpMeasuredDetail(tester, heatmapState('heatmapMedium'));

    for (final (stat, left, width) in [
      ('stat:4', 161.2, 100.22),
      ('stat:5', 285.42, 100.2),
    ]) {
      final note = tester.getRect(detailPart(stat, 'note'));
      expect(note.left, moreOrLessEquals(left, epsilon: 1));
      expect(note.top, moreOrLessEquals(673.67, epsilon: 1));
      expect(note.width, moreOrLessEquals(width, epsilon: 1));
      expect(note.height, 20);
    }
  });

  testWidgets('with long names, the active days have their small text beside '
      'the number', (tester) async {
    final state = heatmapState('heatmapLongNames');
    await pumpMeasuredDetail(tester, state);

    final value = tester.getRect(detailPart('stat:3', 'value'));
    final stat = state.heatmap.stats[3];
    final number = tester.getRect(
      find.descendant(
        of: detailPart('stat:3', 'value'),
        matching: find.text(stat.value),
      ),
    );
    final note = tester.getRect(detailPart('stat:3', 'note'));
    expect(value.left, moreOrLessEquals(37, epsilon: 1));
    expect(value.top, moreOrLessEquals(670.78, epsilon: 1));
    expect(value.size.height, 26);
    expect(note.left - number.right, moreOrLessEquals(8, epsilon: 0.5));
  });

  testWidgets('a small text below that is wider than its column is drawn '
      'whole', (tester) async {
    await pumpHeatmapDetail(tester, measuredHeatmap(), size: _mediumRoom);
    final note = tester.getRect(detailPart('stat:5', 'note'));
    final text = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: detailPart('stat:5', 'note'),
        matching: find.byType(RichText),
      ),
    );
    expect(text.getMaxIntrinsicWidth(double.infinity), greaterThan(note.width));

    final photo = await capturePixels(tester);

    // Nothing else is there: the next section starts 40 px after the column.
    final ground = clayPalette(Tone.dark).bg;
    expect([
      for (var x = note.right.ceil() + 1; x < note.right + 20; x++)
        for (var y = note.top.round(); y < note.bottom.round(); y++)
          photo.at(x, y),
    ], contains(isNot(ground)));
  });

  // In a section 618 px wide, `maior do ano: 26` ends 18 px after it: too far
  // for a narrow window, and near enough with a section beside.
  testWidgets('in a narrow window, the small text of the last number goes down '
      'at 8 px after the section, and not at 40', (tester) async {
    await pumpHeatmapDetail(
      tester,
      measuredHeatmap(),
      size: const Size(658, 900),
      isNarrow: true,
    );
    final isBelowInNarrow = _isBelow(tester, 5);
    final narrow = tester.getSize(detailPart('stat:5'));

    // A window as wide as gives the section beside others the same width.
    await pumpHeatmapDetail(
      tester,
      measuredHeatmap(),
      size: const Size(1813, 900),
    );

    expect(tester.getSize(detailPart('stat:5')).width, narrow.width);
    expect(_isBelow(tester, 5), isFalse);
    expect(isBelowInNarrow, isTrue);
  });
}
