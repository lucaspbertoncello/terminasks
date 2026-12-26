import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../input/add_mouse.dart';
import '../look/today_look.dart';
import '../look/today_scene.dart';
import '../sound/play_nothing.dart';
import 'open_over_board.dart';
import 'pump_day.dart';
import 'pump_filter_bar.dart';

/// Longer than any movement of the board: a lit fuse never stops, so nothing
/// waits for the screen to be still.
const Duration _stillness = Duration(seconds: 1);

/// Shows the whole app as today's app was when the [state] of `board_look.json`
/// was measured, with its window, its tasks and its notes. Who asks for
/// a [font] other than Geist Mono loads it first, with `loadAppFonts`. The
/// sounds go to [playSound] while the sound is on, as [isSoundOn] says that it
/// starts. Without [isNoted] there are no notes, and no task points at one, as
/// in what was measured before the cards had their link. Gives the providers of
/// the app.
Future<ProviderContainer> pumpBoard(
  WidgetTester tester,
  String state, {
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  double pixelRatio = 1,
  SoundPlayer playSound = playNothing,
  bool isSoundOn = true,
  bool isNoted = true,
}) async {
  final scene = todayScene();
  final tasks = [...scene.tasks, if (state == 'boardFull') ...scene.crowd];
  final container = await pumpDay(
    tester,
    tasks: isNoted
        ? tasks
        : [for (final task in tasks) task.copyWith(noteId: () => null)],
    categories: scene.categories,
    book: isNoted ? scene.book : null,
    bodies: isNoted ? scene.bodies : const {},
    readNow: () => scene.now,
    filter: state == 'filters' ? _measuredFilter : BoardFilter.empty,
    tone: tone,
    font: font,
    physicalSize: TodayLook.read(state).window * pixelRatio,
    pixelRatio: pixelRatio,
    playSound: playSound,
    isSoundOn: isSoundOn,
  );
  switch (state) {
    case 'emptyDay':
      container.read(openDayProvider.notifier).open(Day(2026, 12, 27));
      await tester.pump();
      // The cards of before go away, and then the new day comes in.
      await tester.pump(_stillness);
    case 'filters':
      container.read(openFacetProvider.notifier).open(FilterFacet.category);
      await tester.pump(_stillness);
      final mouse = await addMouse(tester);
      await mouse.moveTo(tester.getCenter(filterOption(5)));
    case 'noMatch':
      container.read(searchFocusProvider).requestFocus();
      await tester.pump();
      tester.testTextInput.enterText('xyz');
    case 'board' || 'boardNotebook' || 'boardSmallest' || 'boardFull':
      break;
    default:
      await openOverBoard(tester, state);
  }
  await tester.pump();
  await tester.pump(_stillness);
  return container;
}

final BoardFilter _measuredFilter = BoardFilter.empty
    .toggled(FilterFacet.category, 'pes')
    .toggled(FilterFacet.priority, '3');
