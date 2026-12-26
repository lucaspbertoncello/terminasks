import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/list/listed_routines.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/look/look_differences.dart';
import '../../../../support/look/pump_look.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/pixels/capture_pixels.dart';
import '../../../../support/pixels/compare_colors.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_routine_list.dart';

Future<TodayLook> _pump(
  WidgetTester tester,
  String state, {
  required Tone tone,
  List<ListedRoutine>? routines,
}) async {
  final look = TodayLook.read(state, file: 'command_look.json');
  await pumpLook(
    tester,
    look,
    loggedRoutineList(routines ?? sceneRoutines()),
    at: Offset.zero & look.window,
    tone: tone,
    fills: true,
  );
  return look;
}

/// What differs in the panel, but for its bar, which is measured with the
/// border of the box and here stays inside it.
Future<List<String>> _differences(
  WidgetTester tester,
  TodayLook look,
  Tone tone, {
  bool Function(String path)? covers,
}) {
  return lookDifferences(
    tester,
    look,
    tone: tone,
    covers: (path) =>
        path.startsWith('routines') &&
        path != 'routines/scrollbar' &&
        (covers?.call(path) ?? true),
  );
}

/// Clicks `parar` of [id] with a mouse that stays there, over `manter`.
Future<void> _ask(WidgetTester tester, String id) async {
  final mouse = await addMouse(tester);
  final button = tester.getCenter(routinePart(id, 'stop'));
  await mouse.moveTo(button);
  await mouse.down(button);
  await mouse.up();
  await tester.pumpAndSettle();
}

void main() {
  for (final tone in Tone.values) {
    for (final (state, routines) in <(String, List<ListedRoutine>?)>[
      ('routines', null),
      ('routinesSmallest', null),
      ('routinesEmpty', const []),
    ]) {
      testWidgets('is as today in $state, in ${tone.code}', (tester) async {
        final look = await _pump(tester, state, tone: tone, routines: routines);
        await tester.pumpAndSettle();

        expect(await _differences(tester, look, tone), isEmpty);
      }, variant: onWindows);
    }

    testWidgets('is as today in routinesAsk, in ${tone.code}', (tester) async {
      final look = await _pump(tester, 'routinesAsk', tone: tone);

      await _ask(tester, 'gym');

      expect(await _differences(tester, look, tone), isEmpty);
    }, variant: onWindows);

    testWidgets('its buttons are as today under the mouse, in ${tone.code}', (
      tester,
    ) async {
      final look = await _pump(tester, 'routinesHover', tone: tone);
      final mouse = await addMouse(tester);

      await mouse.moveTo(tester.getCenter(routinePart('reading', 'edit')));
      await tester.pumpAndSettle();
      final atEdit = await _differences(
        tester,
        look,
        tone,
        covers: (path) => !path.endsWith('/stop'),
      );
      await mouse.moveTo(tester.getCenter(routinePart('reading', 'stop')));
      await tester.pumpAndSettle();
      final atStop = await _differences(
        tester,
        look,
        tone,
        covers: (path) => path.endsWith('/stop'),
      );

      expect([...atEdit, ...atStop], isEmpty);
    }, variant: onWindows);

    testWidgets('in a low window its bar stands inside the border, with the '
        'colors of today, in ${tone.code}', (tester) async {
      final look = TodayLook.read(
        'routinesSmallest',
        file: 'command_look.json',
      );
      await pumpLoggedList(tester, tone: tone, physicalSize: look.window);

      final box = tester.getRect(routineBox);
      final bar = tester.getRect(listPart('scrollbar'));
      expect(
        bar,
        Rect.fromLTRB(
          box.right - 12,
          box.top + 1,
          box.right - 1,
          box.bottom - 1,
        ),
      );
      final photo = await capturePixels(tester);
      for (final probe in look.parts['routines/scrollbar']!.probes) {
        final color = photo.at(probe.at.dx.round(), probe.at.dy.round());
        final today = (tone == Tone.dark ? probe.dark : probe.light)!;
        expect(
          isCloseColor(color, today, 3),
          isTrue,
          reason: '${probe.side} at ${probe.at} is ${colorCode(color)}',
        );
      }
    }, variant: onWindows);
  }
}
