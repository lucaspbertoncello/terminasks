import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';

import '../support/database/refused_writes.dart';
import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';
import '../support/pump/pump_toasts.dart';
import '../support/tasks/sample_task.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

bool _isTitleFocused(WidgetTester tester) {
  return hasFocus(tester, formPart('titleField'));
}

void main() {
  testWidgets('a new task: the button, the title and Enter put it in the '
      'column, and the button gets the focus back', (tester) async {
    await pumpDay(tester);

    await openNewTask(tester);
    expect(formBox, findsOneWidget);
    expect(_isTitleFocused(tester), isTrue);
    await writeText(tester, 'Podar a roseira');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(cardTitles(tester, status: TaskStatus.todo), ['Podar a roseira']);
    expect(hasFocus(tester, newTaskButton), isTrue);
  }, variant: onWindows);

  testWidgets('an edited task: two clicks on the card, another title and '
      'salvar change it, and the card gets the focus back', (tester) async {
    await pumpDay(
      tester,
      tasks: [
        sampleTask(),
        sampleTask(id: 't2'),
      ],
    );

    await openTask(tester, 't1');
    expect(writtenInForm(tester, 'titleField'), 'Regar as plantas');
    expect(_isTitleFocused(tester), isTrue);
    await writeText(tester, 'Podar a roseira');
    await clickOn(tester, formPart('submit'));
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(
      cardTitles(tester),
      unorderedEquals(['Podar a roseira', 'Regar as plantas']),
    );
    expect(hasFocus(tester, cardPart('t1')), isTrue);
  }, variant: onWindows);

  testWidgets('a refused task keeps the form open with what was written and '
      'why, until the database takes it', (tester) async {
    final container = await pumpDay(tester);
    final database = container.read(appDatabaseProvider);
    await tester.runAsync(() => refuseWrites(database, 'tasks'));
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);
    expect(formBox, findsOneWidget);
    expect(writtenInForm(tester, 'titleField'), 'Podar a roseira');
    expect(find.text(_refused), findsOneWidget);
    expect(cardTitles(tester), isEmpty);

    await tester.runAsync(() => acceptWrites(database));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);
    expect(formBox, findsNothing);
    expect(cardTitles(tester), ['Podar a roseira']);
  }, variant: onWindows);

  testWidgets('excluir in the form takes the card away and says so', (
    tester,
  ) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await openTask(tester, 't1');

    await clickOnForm(tester, 'delete');
    await clickOn(tester, formPart('deleteConfirm'));
    await waitForDatabase(tester);
    await tester.pump(const Duration(milliseconds: 300));

    expect(formBox, findsNothing);
    expect(cardPart('t1'), findsNothing);
    expect(toastOf('tarefa excluída'), findsOneWidget);
    final left = await tester.runAsync(
      () => container.read(tasksRepositoryProvider).ofDay(Day(2026, 12, 24)),
    );
    expect(left, isEmpty);
    await tester.pump(const Duration(seconds: 4));
  }, variant: onWindows);

  testWidgets('a refused deletion keeps the form open and says why, and the '
      'card stays', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    final database = container.read(appDatabaseProvider);
    await tester.runAsync(() => refuseWrites(database, 'tasks'));
    await openTask(tester, 't1');

    await clickOnForm(tester, 'delete');
    await clickOn(tester, formPart('deleteConfirm'));
    await settleLayer(tester);

    expect(formBox, findsOneWidget);
    expect(find.text(_refused), findsOneWidget);
    expect(cardPart('t1'), findsOneWidget);
    expect(shownToasts, findsNothing);
  }, variant: onWindows);

  testWidgets('a notice in sight is not darkened by the form that opens', (
    tester,
  ) async {
    final container = await pumpDay(tester);
    container.read(toastProvider.notifier).show('tarefa criada');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    // Inside of its border, where there are no letters.
    final corner = tester.getTopLeft(shownToasts) + const Offset(6, 4);
    Future<Color> colorOfNotice() async {
      final pixels = await capturePixels(tester);
      return pixels.at(corner.dx.round(), corner.dy.round());
    }

    final before = await colorOfNotice();
    await openNewTask(tester);

    expect(backdrop, findsOneWidget);
    expect(await colorOfNotice(), before);
    await tester.pump(const Duration(seconds: 4));
  }, variant: onWindows);
}
