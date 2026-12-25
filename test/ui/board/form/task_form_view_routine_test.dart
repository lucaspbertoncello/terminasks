import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/form/dialog/failure_line.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';

import '../../../support/database/refused_writes.dart';
import '../../../support/database/routine_form_scene.dart';
import '../../../support/fakes/watched_tasks_repository.dart';
import '../../../support/input/click_on.dart';
import '../../../support/input/press_with_control.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_layers.dart';
import '../../../support/pump/pump_task_form.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';

/// The app with a routine of every day, with the form of today's open and
/// another title written in it.
Future<ProviderContainer> _openFixed(WidgetTester tester) async {
  final container = await pumpDay(
    tester,
    parts: [samplePart()],
    categories: [waterCategory],
    overrides: [watchedTasksRepository()],
  );
  await openTask(tester, todayRoutineId);
  await writeText(tester, 'Podar a roseira');
  return container;
}

/// The titles of the tasks of the day [day] of December.
Future<List<String>> _titlesOn(
  WidgetTester tester,
  ProviderContainer container,
  int day,
) async {
  final tasks = await tester.runAsync(
    () => container.read(tasksRepositoryProvider).ofDay(Day(2026, 12, day)),
  );
  return [for (final task in tasks ?? const <Task>[]) task.title];
}

void main() {
  testWidgets('só neste dia saves this day alone and closes', (tester) async {
    final container = await _openFixed(tester);

    await clickOn(tester, formPart('onlyThisDay'));
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(await _titlesOn(tester, container, 24), ['Podar a roseira']);
    expect(await _titlesOn(tester, container, 25), ['Regar as plantas']);
  }, variant: onWindows);

  testWidgets('Ctrl+Enter saves in all the days', (tester) async {
    final container = await _openFixed(tester);

    await pressWithControl(tester, LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(await _titlesOn(tester, container, 25), ['Podar a roseira']);
  }, variant: onWindows);

  testWidgets('parar de repetir stops the routine and closes', (tester) async {
    final container = await _openFixed(tester);

    await clickOn(tester, formPart('delete'));
    await settleLayer(tester);
    await clickOn(tester, formPart('deleteStop'));
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(await _titlesOn(tester, container, 25), isEmpty);
  }, variant: onWindows);

  for (final (name, parts) in [
    ('só neste dia', ['onlyThisDay']),
    ('parar de repetir', ['delete', 'deleteStop']),
  ]) {
    testWidgets('$name refused keeps the form open, with the reason and what '
        'was written', (tester) async {
      final container = await _openFixed(tester);
      final database = container.read(appDatabaseProvider);
      await tester.runAsync(
        () => refuseWrites(
          database,
          name == 'só neste dia' ? 'tasks' : 'routine_versions',
        ),
      );

      for (final part in parts) {
        await clickOn(tester, formPart(part));
        await settleLayer(tester);
      }

      expect(formBox, findsOneWidget);
      expect(find.byType(FailureLine), findsOneWidget);
      expect(writtenInForm(tester, 'titleField'), 'Podar a roseira');
    }, variant: onWindows);
  }

  testWidgets('two clicks on só neste dia write once', (tester) async {
    final container = await _openFixed(tester);

    await clickOn(tester, formPart('onlyThisDay'));
    await clickOn(tester, formPart('onlyThisDay'));
    await settleLayer(tester);

    expect(formBox, findsNothing);
    final tasks = container.read(tasksRepositoryProvider);
    expect((tasks as WatchedTasksRepository).saved, hasLength(1));
  }, variant: onWindows);

  testWidgets('two clicks on parar de repetir stop the routine once', (
    tester,
  ) async {
    final container = await _openFixed(tester);
    await clickOn(tester, formPart('delete'));
    await settleLayer(tester);

    await clickOn(tester, formPart('deleteStop'));
    await clickOn(tester, formPart('deleteStop'));
    await settleLayer(tester);

    expect(formBox, findsNothing);
    final toasts = container.read(toastProvider);
    expect([for (final toast in toasts) toast.text], [routineStoppedText]);
  }, variant: onWindows);
}
