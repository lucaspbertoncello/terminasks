import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/drag/mouse_in_hand.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/input/cursor_of_mouse.dart';
import '../../../support/look/agenda_state.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_agenda.dart';

const Offset _onHours = Offset(40, 700);

Color? _colorOfNine(WidgetTester tester) => styleOf(tester, '09:00')?.color;

void main() {
  testWidgets('the mouse over the hours says that they are dragged up and '
      'down', (tester) async {
    await pumpAgenda(tester, agendaState('agenda'));
    final mouse = await addMouse(tester);

    await mouse.moveTo(_onHours);
    await tester.pump();

    expect(cursorOfMouse(), SystemMouseCursors.resizeUpDown);
  });

  testWidgets('each 3 px down are 1 px more in the hour, and it asks once in '
      'each frame', (tester) async {
    final calls = <String>[];
    await pumpAgenda(tester, agendaState('agenda'), calls: calls);
    final mouse = await MouseInHand.press(tester, _onHours);
    calls.clear();

    await mouse.moveTo(_onHours + const Offset(0, 9));
    await mouse.moveTo(_onHours + const Offset(200, 30));
    await tester.pump();
    expect(calls, ['hold resizeUpDown', 'hours 54.0']);

    calls.clear();
    await mouse.moveTo(_onHours - const Offset(0, 15));
    await mouse.up();
    expect(calls, ['hours 39.0', 'let go, changed']);
  });

  testWidgets('back where it was, nothing changed', (tester) async {
    final calls = <String>[];
    await pumpAgenda(tester, agendaState('agenda'), calls: calls);
    final mouse = await MouseInHand.press(tester, _onHours);

    await mouse.moveTo(_onHours + const Offset(0, 30));
    await tester.pump();
    await mouse.moveTo(_onHours);
    await mouse.up();

    expect(calls.last, 'let go, the same');
  });

  testWidgets('only the main button of the mouse drags: not the right one, nor '
      'a pen, nor a finger', (tester) async {
    final calls = <String>[];
    await pumpAgenda(tester, agendaState('agenda'), calls: calls);

    for (final (kind, buttons, asked) in [
      (PointerDeviceKind.mouse, kSecondaryButton, isEmpty),
      (PointerDeviceKind.stylus, kPrimaryButton, isEmpty),
      (PointerDeviceKind.touch, kPrimaryButton, isEmpty),
      (PointerDeviceKind.mouse, kPrimaryButton, isNotEmpty),
    ]) {
      final pointer = await tester.startGesture(
        _onHours,
        kind: kind,
        buttons: buttons,
      );
      await pointer.moveBy(const Offset(0, 30));
      await tester.pump();
      await pointer.up();
      expect(calls.where((call) => call != 'touched'), asked);
    }
  });

  testWidgets('the names stay bright while the hours are dragged, also with '
      'the mouse away from them', (tester) async {
    await pumpAgenda(tester, agendaState('agenda'));
    final colors = clayPalette(Tone.dark);
    final mouse = await MouseInHand.press(tester, _onHours);

    await mouse.moveTo(_onHours + const Offset(400, 30));
    await tester.pumpAndSettle();
    expect(_colorOfNine(tester), colors.fg2);

    await mouse.up();
    await tester.pumpAndSettle();
    expect(_colorOfNine(tester), colors.fg3);
  });
}
