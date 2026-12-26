import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/heatmap/tools/heatmap_tools_layout.dart';

import '../../support/fonts/load_app_fonts.dart';
import '../../support/heatmap/shown_heatmap.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/heatmap_steps.dart';
import '../../support/pump/pump_heatmap.dart';
import '../../support/pump/pump_heatmap_detail.dart';
import '../../support/pump/pump_heatmap_tools.dart';

/// What the bar has, from left to right.
const List<String> _ofTools = [
  'previousYear',
  'year',
  'nextYear',
  'measureLabel',
  'measures',
  'unitLabel',
  'units',
  'categories',
  'legend',
];

/// Where the first words of [part] are, as wide as they are written. Words that
/// are cut at the end of their box have to fit in it.
Rect _wordsOf(WidgetTester tester, Finder part, {required String reason}) {
  final words = tester.renderObject<RenderParagraph>(
    find.descendant(of: part, matching: find.byType(RichText)).first,
  );
  final width = words.getMaxIntrinsicWidth(double.infinity);
  if (words.overflow != TextOverflow.visible) {
    expect(
      width,
      lessThanOrEqualTo(words.size.width + 0.01),
      reason: '$reason: "${words.text.toPlainText()}" is cut',
    );
  }
  return words.localToGlobal(Offset.zero) & Size(width, words.size.height);
}

/// Expects none of [places] to be over another.
void _expectApart(Map<String, Rect> places, {required String reason}) {
  final names = places.keys.toList();
  for (final (index, name) in names.indexed) {
    for (final other in names.skip(index + 1)) {
      expect(
        places[name]!.overlaps(places[other]!),
        isFalse,
        reason: '$reason: $name ${places[name]} and $other ${places[other]}',
      );
    }
  }
}

/// Expects each group of the bar to end 12 px or more before its right side, and
/// to start 20 px or more after the one before it in its line. The places go to
/// whole pixels, up to half a pixel away.
void _expectGroupsInMargins(WidgetTester tester, {required String reason}) {
  final end = tester.getRect(toolsPart('tools')).right - 12;
  final groups = <Rect>[];
  tester.renderObject(find.byType(HeatmapToolsLayout)).visitChildren((group) {
    if (group is RenderBox) {
      groups.add(group.localToGlobal(Offset.zero) & group.size);
    }
  });
  expect(groups, hasLength(5));
  for (final (index, group) in groups.indexed) {
    expect(group.right, lessThanOrEqualTo(end + 0.51), reason: reason);
    if (index > 0 && group.top < groups[index - 1].bottom) {
      final gap = group.left - groups[index - 1].right;
      expect(gap, greaterThanOrEqualTo(20 - 1.01), reason: reason);
    }
  }
}

/// Where the words of the summary are, and its lines of categories.
Map<String, Rect> _placesOfSummary(
  WidgetTester tester, {
  required String reason,
}) {
  final Heatmap(:stats, :categoryRows) =
      heatmapOnScreen(tester) ?? (throw StateError('No map on the screen'));
  expect(stats, hasLength(6));
  Rect words(String owner, [String? name]) {
    return _wordsOf(tester, detailPart(owner, name), reason: reason);
  }

  return {
    for (var index = 0; index < 3; index++)
      'heading:$index': words('heading:$index'),
    for (final (index, stat) in stats.indexed)
      for (final part in ['name', 'value', if (stat.note != null) 'note'])
        'stat:$index/$part': words('stat:$index', part),
    for (final (index, _) in categoryRows.indexed)
      'categoryRow:$index': tester.getRect(detailPart('categoryRow:$index')),
  };
}

/// Expects what the heatmap has in words to be whole, inside the part that it
/// is of, and not over anything else.
void _expectWhole(WidgetTester tester, {required String reason}) {
  final tools = {
    for (final part in _ofTools) part: tester.getRect(toolsPart(part)),
  };
  final months = {
    for (var month = 1; month <= 12; month++)
      'month $month': _wordsOf(
        tester,
        heatmapMonth(Day(2026, month, 1).code.substring(0, 7)),
        reason: reason,
      ),
  };
  for (final (box, places) in [
    ('tools', tools),
    ('map', months),
    ('summary', _placesOfSummary(tester, reason: reason)),
  ]) {
    final room = tester.getRect(
      find.descendant(of: heatmapBox, matching: toolsPart(box)),
    );
    for (final MapEntry(key: name, value: place) in places.entries) {
      // The summary scrolls: what is in it may be further down.
      final isInside =
          place.left >= room.left &&
          place.right <= room.right &&
          place.top >= room.top &&
          (place.bottom <= room.bottom || box == 'summary');
      expect(isInside, isTrue, reason: '$reason: $name $place in $room');
    }
    _expectApart(places, reason: reason);
  }
  _expectGroupsInMargins(tester, reason: reason);
}

void main() {
  setUpAll(loadAppFonts);

  for (final font in [AppFont.martian, AppFont.inconsolata]) {
    for (final state in ['heatmap', 'heatmapSmallest']) {
      testWidgets('nothing covers anything in $state, in ${font.code}', (
        tester,
      ) async {
        await pumpHeatmapState(tester, state, font: font);

        _expectWhole(tester, reason: state);
      }, variant: onWindows);
    }
  }

  // The widest letters, where the sections are still side by side and the bar
  // may take one line or two.
  for (final font in [
    AppFont.martian,
    AppFont.roboto,
    AppFont.space,
    AppFont.ubuntu,
  ]) {
    testWidgets('nothing covers anything in a window of 1101 to 1300 px, in '
        '${font.code}', (tester) async {
      await pumpHeatmapState(tester, 'heatmapMedium', font: font);

      for (var width = 1101.0; width <= 1300; width += 10) {
        tester.view.physicalSize = Size(width, 720);
        await tester.pump();
        await tester.pump();

        expect(tester.getSize(heatmapBox).width, width - 32);
        _expectWhole(tester, reason: '$width px');
      }
    }, variant: onWindows);
  }
}
