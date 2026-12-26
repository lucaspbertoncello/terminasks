import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);

Task _taskIn(TaskStatus status, Day day) {
  return sampleTask().copyWith(status: status, day: day);
}

void main() {
  group('landingNotice, for a task that was', () {
    for (final (name, from, fromDay, to, toDay, expected) in [
      (
        'completed on another day',
        TaskStatus.todo,
        Day(2026, 12, 26),
        TaskStatus.done,
        _today,
        'concluída: está no feito de hoje',
      ),
      (
        'reopened into today',
        TaskStatus.done,
        Day(2026, 12, 23),
        TaskStatus.late,
        _today,
        'reaberta: foi para hoje',
      ),
      (
        'moved to today',
        TaskStatus.todo,
        Day(2026, 12, 26),
        TaskStatus.doing,
        _today,
        'movida: foi para hoje',
      ),
      (
        'completed into a day that is not today',
        TaskStatus.todo,
        _today,
        TaskStatus.done,
        Day(2026, 12, 28),
        'concluída: está no feito de seg, 28 de dezembro',
      ),
      (
        'reopened into a day that is not today',
        TaskStatus.done,
        _today,
        TaskStatus.todo,
        Day(2026, 12, 28),
        'reaberta: foi para seg, 28 de dezembro',
      ),
      (
        'moved to a day that is not today',
        TaskStatus.todo,
        _today,
        TaskStatus.todo,
        Day(2026, 12, 28),
        'movida: foi para seg, 28 de dezembro',
      ),
    ]) {
      test(name, () {
        final notice = landingNotice(
          _taskIn(from, fromDay),
          _taskIn(to, toDay),
          openDay: fromDay,
          today: _today,
        );

        expect(notice, expected);
      });
    }

    test('kept in the open day, is null, whether or not it is today', () {
      for (final openDay in [_today, Day(2026, 12, 26)]) {
        final notice = landingNotice(
          _taskIn(TaskStatus.todo, openDay),
          _taskIn(TaskStatus.done, openDay),
          openDay: openDay,
          today: _today,
        );

        expect(notice, isNull);
      }
    });
  });

  test('createdNotice always tells the date, today too', () {
    expect(createdNotice(_today), 'tarefa marcada para qui, 24 de dezembro');
    expect(
      createdNotice(Day(2026, 12, 28)),
      'tarefa marcada para seg, 28 de dezembro',
    );
  });

  test('createdByCommandText tells the title', () {
    expect(createdByCommandText('Comprar pão'), 'criada: Comprar pão');
  });

  test('movedByEditNotice tells the date', () {
    expect(
      movedByEditNotice(Day(2026, 12, 25)),
      'tarefa movida para sex, 25 de dezembro',
    );
  });

  test('what the form did is told in the words of today', () {
    expect(createdOutsideFilterText, 'criada, mas fora do filtro de agora');
    expect(deletedText, 'tarefa excluída');
  });

  test('deleteQuestionText asks by the title, in the words of today', () {
    final task = sampleTask().copyWith(title: 'Comprar pão');

    expect(
      deleteQuestionText(task),
      'excluir "Comprar pão"? s confirma, outra tecla cancela',
    );
    expect(deletionCancelledText, 'cancelado');
  });

  test('deleteQuestionText of a fixed task says that it is only of its '
      'day', () {
    final task = sampleTask().copyWith(title: 'Nadar', routineId: () => 'gym');

    expect(
      deleteQuestionText(task),
      'excluir "Nadar" só deste dia? s confirma, outra tecla cancela',
    );
  });

  test('rolloverNotice counts one or many', () {
    expect(rolloverNotice(1), 'virou o dia: 1 tarefa foi para atrasado');
    expect(rolloverNotice(3), 'virou o dia: 3 tarefas foram para atrasado');
  });

  test('writeFailureText tells a full disk from any other refusal', () {
    String textWith({required bool isDiskFull}) => writeFailureText(
      WriteFailure(isDiskFull: isDiskFull, cause: 'refused'),
    );

    expect(
      textWith(isDiskFull: true),
      'sem espaço no disco; a mudança foi desfeita',
    );
    expect(
      textWith(isDiskFull: false),
      'o banco recusou a gravação; a mudança foi desfeita',
    );
  });

  test('movedAnnouncement says the column with a capital letter', () {
    for (final (status, expected) in [
      (TaskStatus.late, 'Regar as plantas: Atrasado.'),
      (TaskStatus.todo, 'Regar as plantas: A fazer.'),
      (TaskStatus.doing, 'Regar as plantas: Fazendo.'),
      (TaskStatus.done, 'Regar as plantas: Feito.'),
    ]) {
      expect(movedAnnouncement(_taskIn(status, _today)), expected);
    }
  });
}
