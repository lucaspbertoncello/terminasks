import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/board/board_screen.dart';

import '../support/drag/size_of_agenda.dart';
import '../support/input/focused_name.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';

final AgendaSize _tall = AgendaSize.standard.withHourHeight(50);

/// Shows the agenda with taller hours, and goes by Tab from `restaurar` to the
/// first day of the header.
Future<void> _pumpOnMonday(WidgetTester tester) async {
  await pumpAgendaDay(
    tester,
    overrides: [initialAgendaSizeProvider.overrideWithValue(_tall)],
  );
  final restore = find.byKey(const ValueKey('restore'));
  Focus.of(tester.element(restore)).requestFocus();
  await tester.pump();
  await pressTab(tester);
  await tester.pump();
  expect(focusedName(), 'segunda-feira');
}

void main() {
  for (final key in ['{', '}']) {
    testWidgets('$key takes the days of the header away, and the focus is with '
        'the app: Enter does not restore the size', (tester) async {
      await _pumpOnMonday(tester);

      await pressCharacter(tester, key);
      await waitForDatabase(tester);

      final frame = FocusScope.of(tester.element(find.byType(BoardScreen)));
      expect(FocusManager.instance.primaryFocus, frame);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(agendaSizeOf(tester), _tall);
    }, variant: onWindows);
  }

  testWidgets('another day of the same week leaves the focus where it was in '
      'the header', (tester) async {
    await _pumpOnMonday(tester);

    await pressCharacter(tester, ']');
    await waitForDatabase(tester);

    expect(focusedName(), 'segunda-feira');
  }, variant: onWindows);
}
