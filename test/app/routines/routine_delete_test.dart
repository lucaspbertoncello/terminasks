import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/cursor/framed_card.dart';
import '../../support/database/routine_form_scene.dart';
import '../../support/input/click_on.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/press_character.dart';
import '../../support/pixels/style_of.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_task_form.dart';
import '../../support/pump/pump_week.dart';
import '../../support/routines/sample_part.dart';
import '../../support/routines/water_category.dart';
import '../../support/tasks/sample_task.dart';

const String _question =
    'excluir "Regar as plantas" só deste dia? s confirma, outra tecla cancela';
const String _removed = 'removida só deste dia';

/// What a card takes to go away, and the first frame after it.
const Duration _cardOut = Duration(milliseconds: 201);

final Day _yesterday = Day(2026, 12, 23);
final Day _tomorrow = Day(2026, 12, 25);

/// The card of the routine of every day on [day].
Finder _cardOn(Day day) => cardPart('r1@${day.code}');

/// Shows the app with a routine of every day and an ordinary task.
Future<ProviderContainer> _pump(WidgetTester tester) {
  return pumpDay(
    tester,
    tasks: [sampleTask()],
    parts: [samplePart()],
    categories: [waterCategory],
  );
}

/// Asks by the keyboard to delete the one of today of the routine.
Future<ProviderContainer> _ask(WidgetTester tester) async {
  final container = await _pump(tester);
  container.read(cardFocusProvider(todayRoutineId)).requestFocus();
  await tester.pump();
  await pressCharacter(tester, 'd');
  await tester.pump();
  return container;
}

/// Opens the form of the one of today, and answers its question with [answer].
Future<void> _deleteByForm(WidgetTester tester, String answer) async {
  await _pump(tester);
  await openTask(tester, todayRoutineId);
  for (final part in ['delete', answer]) {
    await clickOn(tester, formPart(part));
    await settleLayer(tester);
  }
  expect(formBox, findsNothing);
}

void main() {
  testWidgets('d asks to delete it only from this day, and s does it', (
    tester,
  ) async {
    await _ask(tester);
    final colors = clayPalette(Tone.dark);
    expect(styleOf(tester, _question)?.color, colors.red);

    await pressCharacter(tester, 's');
    await waitForDatabase(tester);
    await tester.pump(_cardOut);
    await waitForDatabase(tester);

    expect(cardPart(todayRoutineId), findsNothing);
    expect(styleOf(tester, _removed)?.color, colors.green);
    expect(tester.takeAnnouncements().map((said) => said.message), [
      _question,
      _removed,
    ]);
    // 2599 ms after the answer.
    await tester.pump(const Duration(milliseconds: 2398));
    expect(find.text(_removed), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text(_removed), findsNothing);
    await openDayTab(tester, _tomorrow);
    expect(_cardOn(_tomorrow), findsOneWidget);
  }, variant: onWindows);

  testWidgets('the cursor goes to the card beside it', (tester) async {
    final container = await _ask(tester);

    await pressCharacter(tester, 's');
    await settleLayer(tester);
    // The frame of the cursor only goes once the card is out.
    await settleLayer(tester);

    expect(container.read(selectedTaskProvider), 't1');
    expect(hasFocus(tester, cardPart('t1')), isTrue);
    expect(await isFramed(tester, 't1'), isTrue);
  }, variant: onWindows);

  testWidgets('another key leaves it on this day', (tester) async {
    await _ask(tester);

    await pressCharacter(tester, 'j');
    await settleLayer(tester);

    expect(find.text(_question), findsNothing);
    expect(cardPart(todayRoutineId), findsOneWidget);
  }, variant: onWindows);

  testWidgets('só este dia, in the form, takes it from today and leaves '
      'tomorrow', (tester) async {
    await _deleteByForm(tester, 'deleteDay');

    expect(cardPart(todayRoutineId), findsNothing);
    expect(cardPart('t1'), findsOneWidget);
    await openDayTab(tester, _tomorrow);
    expect(_cardOn(_tomorrow), findsOneWidget);
  }, variant: onWindows);

  testWidgets('parar de repetir takes it from today on, and leaves yesterday, '
      'which was skipped', (tester) async {
    await _deleteByForm(tester, 'deleteStop');

    expect(cardPart(todayRoutineId), findsNothing);
    expect(cardPart('t1'), findsOneWidget);
    await openDayTab(tester, _tomorrow);
    expect(_cardOn(_tomorrow), findsNothing);
    await openDayTab(tester, _yesterday);
    expect(
      find.descendant(of: _cardOn(_yesterday), matching: find.text('pulada')),
      findsOneWidget,
    );
  }, variant: onWindows);
}
