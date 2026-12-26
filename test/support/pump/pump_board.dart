import 'package:flutter/gestures.dart';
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
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../input/add_mouse.dart';
import '../input/press_character.dart';
import '../look/today_look.dart';
import '../look/today_scene.dart';
import '../sound/play_nothing.dart';
import 'pump_cards.dart';
import 'pump_day.dart';
import 'pump_filter_bar.dart';
import 'pump_layers.dart';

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
    case 'formNew':
      layersOf(tester).open(const TaskFormLayer(NewTaskTarget()));
      await settleLayer(tester);
    case 'help':
      layersOf(tester).open(const HelpLayer());
      await settleLayer(tester);
    case 'deleteQuestion':
      container.read(selectedTaskProvider.notifier).select('essay');
      await tester.pump();
      await pressCharacter(tester, 'd');
    case 'dragging':
      await _dragMeasuredCard(tester);
  }
  await tester.pump();
  await tester.pump(_stillness);
  return container;
}

/// Takes `dinner` from what is to do to what is under way, as it was measured.
/// It is still in the hand when the test ends.
Future<void> _dragMeasuredCard(WidgetTester tester) async {
  final press = tester.getCenter(cardPart('dinner', 'title'));
  final mouse = await tester.startGesture(press, kind: PointerDeviceKind.mouse);
  final way = Offset(1198 - press.dx, -60);
  for (final part in [0.1, 0.4, 0.7, 1.0]) {
    await mouse.moveTo(press + way * part);
    await tester.pump();
  }
}

final BoardFilter _measuredFilter = BoardFilter.empty
    .toggled(FilterFacet.category, 'pes')
    .toggled(FilterFacet.priority, '3');
