import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../support/fonts/load_app_fonts.dart';
import '../../support/look/font_exceptions.dart';
import '../../support/look/look_differences.dart';
import '../../support/look/today_look.dart';
import '../../support/platform/on_windows.dart';
import '../../support/platform/only_on_windows.dart';
import '../../support/pump/pump_board.dart';

/// The states of `font_look.json`. Geist Mono has its own test.
final Map<String, FontExceptions> _states = {
  for (final font in AppFont.values)
    if (font != AppFont.geist) font.code: FontExceptions(font),
  for (final font in [AppFont.martian, AppFont.inconsolata])
    '${font.code}Smallest': FontExceptions(font, isSmallest: true),
};

/// The cap of the arrows.
const Set<String> _hints = {'hint:2', 'hint:2/key:1'};

/// What of the late cards today's app draws wider in Inconsolata, in the
/// smallest window.
const Set<String> _lateCards = {
  'card:books',
  'card:books/title',
  'card:books/description',
  'card:books/move',
  'card:books/move/arrow',
  'card:filter',
  'card:filter/title',
  'card:filter/move',
  'card:filter/move/arrow',
};

TodayLook _lookOf(String state) {
  return TodayLook.read(state, file: 'font_look.json');
}

void main() {
  setUpAll(loadAppFonts);

  for (final MapEntry(key: state, value: exceptions) in _states.entries) {
    testWidgets(
      'the board is the one of today in $state',
      (tester) async {
        final look = _lookOf(state);
        await pumpBoard(
          tester,
          exceptions.isSmallest ? 'boardSmallest' : 'board',
          font: exceptions.font,
          // Its cards were measured before they had the link of their note.
          isNoted: false,
        );

        final differences = await lookDifferences(
          tester,
          look,
          tone: Tone.dark,
          covers: exceptions.covers,
          shiftOf: exceptions.shiftOf,
          lettersDownOf: (path) =>
              exceptions.lettersDownOf(path, look.parts[path]!),
          sideSlackOf: exceptions.sideSlackOf,
        );

        expect(tester.view.physicalSize, look.window);
        expect(differences, isEmpty);
      },
      variant: onWindows,
      skip: onlyOnWindows != null,
    );
  }

  for (final (font, height, weekday, tops) in const [
    // `hoje` stands 1 px lower, and pushes what is under it.
    (AppFont.jetbrains, 95.0, 26.0, (month: 91.0, time: 121.0, seconds: 126.0)),
    // `hoje` stands 1 px higher than today, and with it what is under it.
    (AppFont.plex, 94.0, 25.0, (month: 90.0, time: 120.0, seconds: 125.0)),
  ]) {
    testWidgets('in ${font.code}, what is under the weekday stands 1 px from '
        'today', (tester) async {
      await pumpBoard(tester, 'board', font: font);

      final date = find.byKey(const ValueKey('date'));
      Rect placeOf(String part) => tester.getRect(
        find.descendant(of: date, matching: find.byKey(ValueKey(part))),
      );
      expect(tester.getRect(date).height, height);
      expect(placeOf('weekday').height, weekday);
      expect(placeOf('month').top, tops.month);
      expect(placeOf('time').top, tops.time);
      expect(placeOf('seconds').top, tops.seconds);
    });
  }

  test('only this is left out', () {
    // Of the bar at the top the whole groups; of the rest, each path.
    const bar = [
      'weekPrevious',
      'weekNext',
      'dayIndicator',
      'day',
      'todayButton',
      'newTaskButton',
      'search',
      'clearFilters',
    ];
    String nameOf(String path) {
      final group = path.split(RegExp('[/:]')).first;
      return bar.contains(group) ? group : path;
    }

    for (final MapEntry(key: state, value: exceptions) in _states.entries) {
      final paths = _lookOf(state).parts.keys;
      final leftOut = {
        for (final path in paths)
          if (!exceptions.covers(path)) nameOf(path),
      };

      expect(leftOut, switch (state) {
        'jetbrains' => {..._hints, 'date'},
        // There today's app has `clearFilters` under the view switcher, out of
        // sight, and part of the status.
        'martianSmallest' => {
          ...bar.where((group) => group != 'clearFilters'),
          'filter:status',
          for (final part in ['name', 'value', 'arrow']) 'filter:status/$part',
        },
        'inconsolataSmallest' => {...bar, ..._lateCards},
        _ => _hints,
      }, reason: state);
    }
  });
}
