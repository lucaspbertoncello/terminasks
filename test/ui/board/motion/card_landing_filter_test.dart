import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/input/click_on.dart';
import '../../../support/motion/change_board.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';

const String _outOfSight = 'fora do filtro: a tarefa saiu da vista';
const Duration _step = Duration(milliseconds: 20);
const Duration _exit = Duration(milliseconds: 200);

final BoardFilter _onlyToDo = BoardFilter.empty.toggled(
  FilterFacet.status,
  'todo',
);

String? _messageOf(ProviderContainer container) {
  return container.read(statusMessageProvider)?.text;
}

/// Shows `t1` and `t2` to do, as [filter] leaves them, and completes `t1` with
/// [selected] as the selected one.
Future<ProviderContainer> _complete(
  WidgetTester tester, {
  required BoardFilter filter,
  required String selected,
}) async {
  final container = await pumpDay(
    tester,
    tasks: [
      sampleTask(),
      sampleTask(id: 't2').copyWith(position: 1),
    ],
    filter: filter,
  );
  await clickOn(tester, cardPart('t1', 'box'));
  container.read(selectedTaskProvider.notifier).select(selected);
  await waitForDatabase(tester);
  return container;
}

void main() {
  testWidgets('a card whose task still passes the filter lands and is the '
      'selected one', (tester) async {
    final container = await _complete(
      tester,
      filter: _onlyToDo
          .toggled(FilterFacet.status, 'done')
          .toggled(FilterFacet.category, noCategoryCode),
      selected: 't2',
    );

    await tester.pump(wholeFlight);
    await tester.pump();

    expect(container.read(selectedTaskProvider), 't1');
    expect(_messageOf(container), isNull);
    expectAllLanded(tester, container);
  });

  for (final (selected, left) in [('t1', null), ('t2', 't2')]) {
    testWidgets('a card whose task does not pass the filter anymore lands, and '
        'only then leaves: with $selected selected, it leaves '
        '$left', (tester) async {
      final container = await _complete(
        tester,
        filter: BoardFilter.empty.withText('regar'),
        selected: selected,
      );
      await changeBoard(tester, container, (tasks) async {
        final task = await tasks.find('t1');
        await tasks.save(task!.copyWith(title: 'Podar as plantas'));
      });
      expect(flyingCopy('t1'), findsOneWidget);
      expect(_messageOf(container), isNull);

      while (flyingCopy('t1').evaluate().isNotEmpty) {
        await tester.pump(_step);
      }
      await tester.pump(Duration.zero);
      expect(_messageOf(container), _outOfSight);
      expect(
        container.read(statusMessageProvider)?.kind,
        StatusMessageKind.info,
      );
      expect(container.read(selectedTaskProvider), left);
      expect(isVeiled(tester, cardPart('t1')), isFalse);
      expect(opacityOf(tester, 't1'), 1);
      await tester.pump(_exit * 0.5);
      expect(opacityOf(tester, 't1'), inExclusiveRange(0.5, 1));
      await tester.pump(_exit * 0.5 + _step);
      expect(cardPart('t1'), findsNothing);
      await tester.pump(wholeFlight);
      expectAllLanded(tester, container);
    });

    testWidgets('a card whose column the filter hides leaves from where it is: '
        'with $selected selected, it leaves $left', (tester) async {
      final container = await _complete(
        tester,
        filter: _onlyToDo,
        selected: selected,
      );
      final place = slotOf(tester, 't1');

      expect(tester.takeAnnouncements().map((said) => said.message), [
        'Regar as plantas: Feito.',
        '1 de 2',
        _outOfSight,
      ]);
      expect(columnOf(TaskStatus.done), findsNothing);
      expect(flyingCopy('t1'), findsNothing);
      expect(_messageOf(container), _outOfSight);
      expect(container.read(selectedTaskProvider), left);
      await tester.pump(_exit * 0.5);
      expect(slotOf(tester, 't1'), place);
      expect(opacityOf(tester, 't1'), inExclusiveRange(0.5, 1));
      await tester.pump(_exit * 0.5 + _step);
      expect(cardPart('t1'), findsNothing);
      await tester.pump(wholeFlight);
      expectAllLanded(tester, container);
    });
  }

  testWidgets('the message of the filter is there for 2,6 s', (tester) async {
    final container = await _complete(
      tester,
      filter: _onlyToDo,
      selected: 't2',
    );

    await tester.pump(const Duration(milliseconds: 2599));
    expect(_messageOf(container), _outOfSight);
    await tester.pump(const Duration(milliseconds: 1));
    expect(_messageOf(container), isNull);
  });
}
