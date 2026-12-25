import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';

import '../support/fakes/fake_settings_repository.dart';
import '../support/input/click_on.dart';
import '../support/input/press_tone_key.dart';
import '../support/platform/ask_to_close.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/tasks/sample_task.dart';

void main() {
  testWidgets('a task completed just before closing is saved first', (
    tester,
  ) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    Future<TaskStatus?> savedStatus() async {
      final tasks = container.read(tasksRepositoryProvider);
      return (await tester.runAsync(() => tasks.find('t1')))?.status;
    }

    final ahead = _holdWrites(container);

    await clickOn(tester, cardPart('t1', 'box'));
    final answers = askToClose(tester);
    await waitForDatabase(tester);
    expect(answers, isEmpty);
    expect(await savedStatus(), TaskStatus.todo);

    ahead.complete();
    await waitForDatabase(tester);
    expect(answers, [AppExitResponse.exit]);
    expect(await savedStatus(), TaskStatus.done);
  });

  for (final (name, change)
      in <(String, Future<void> Function(WidgetTester, ProviderContainer))>[
        ('a tone', (tester, _) => pressToneKey(tester)),
        (
          'a filter',
          (_, container) async => container
              .read(boardFilterProvider.notifier)
              .toggle(FilterFacet.priority, '3'),
        ),
      ]) {
    testWidgets('$name chosen just before closing is saved first', (
      tester,
    ) async {
      final container = await pumpDay(tester);
      final settings =
          container.read(settingsRepositoryProvider) as FakeSettingsRepository;
      final ahead = _holdWrites(container);

      await change(tester, container);
      final answers = askToClose(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(answers, isEmpty);
      expect(settings.written, isEmpty);

      ahead.complete();
      await tester.pump();
      expect(answers, [AppExitResponse.exit]);
      expect(settings.written, hasLength(1));
      await tester.pump(const Duration(seconds: 2));
    });
  }
}

/// Leaves every write asked from now on behind one that lasts until the
/// returned gate opens.
Completer<void> _holdWrites(ProviderContainer container) {
  final gate = Completer<void>();
  unawaited(container.read(writeQueueProvider).run(() => gate.future));
  return gate;
}
