import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../input/add_mouse.dart';
import '../input/press_character.dart';
import '../look/routine_scene.dart';
import '../look/today_look.dart';
import 'pump_cards.dart';
import 'pump_day.dart';
import 'pump_layers.dart';
import 'pump_task_form.dart';

/// Shows the whole app over the week of `routine_look.json` and takes it, by
/// the keys and the mouse, to where today's app was when [state] was measured,
/// in its window or in one of [physicalSize].
///
/// Gives the mouse, which is away from everything: the states that need it over
/// something are for who asked to move it.
Future<TestGesture> pumpRoutines(
  WidgetTester tester,
  String state, {
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  Size? physicalSize,
}) async {
  final scene = routineScene();
  await pumpDay(
    tester,
    tasks: scene.tasks,
    parts: scene.parts,
    removed: scene.removed,
    categories: scene.categories,
    readNow: () => scene.now,
    tone: tone,
    font: font,
    physicalSize:
        physicalSize ?? TodayLook.read(state, file: 'routine_look.json').window,
  );
  final mouse = await addMouse(tester);
  await _goTo(tester, mouse, state);
  await mouse.moveTo(Offset.zero);
  await settleLayer(tester);
  return mouse;
}

Future<void> _click(WidgetTester tester, TestGesture mouse, Finder part) async {
  await mouse.moveTo(tester.getCenter(part));
  await mouse.down(tester.getCenter(part));
  await mouse.up();
  await settleLayer(tester);
}

Future<void> _edit(WidgetTester tester, TestGesture mouse, String id) async {
  await _click(tester, mouse, cardPart(id));
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await settleLayer(tester);
}

Future<void> _goToYesterday(WidgetTester tester) async {
  await pressCharacter(tester, '[');
  await settleLayer(tester);
}

Future<void> _openNew(WidgetTester tester) async {
  await pressCharacter(tester, 'n');
  await settleLayer(tester);
}

Future<void> _goTo(WidgetTester tester, TestGesture mouse, String state) async {
  switch (state) {
    case 'board' || 'boardSmallest':
      break;
    case 'pastDay' || 'hover':
      await _goToYesterday(tester);
    case 'formNew':
      await _openNew(tester);
    case 'formPickSmallest':
      await _openNew(tester);
      await _click(tester, mouse, formPart('repeat:pick'));
    case 'formPick' || 'formHover':
      await _openNew(tester);
      await _click(tester, mouse, formPart('repeat:pick'));
      await _click(tester, mouse, formPart('weekday:1'));
    case 'form':
      await _edit(tester, mouse, 'plants@2026-12-24');
    case 'formPast':
      await _goToYesterday(tester);
      await _edit(tester, mouse, 'plants@2026-12-23');
    case 'formChanged':
      await _edit(tester, mouse, 'plants@2026-12-24');
      await _click(tester, mouse, formPart('repeat:every'));
    case 'formDelete':
      await _edit(tester, mouse, 'gym@2026-12-24');
      await _click(tester, mouse, formPart('delete'));
    case 'deleteQuestion':
      await _click(tester, mouse, cardPart('gym@2026-12-24'));
      await pressCharacter(tester, 'd');
    default:
      throw ArgumentError.value(state, 'state', 'Nothing leads to it');
  }
}
