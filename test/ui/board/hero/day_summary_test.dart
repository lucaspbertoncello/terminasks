import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/day_progress.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/hero/day_summary.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';
import '../../../support/tasks/sample_task.dart';

final _colors = clayPalette(Tone.dark);

void main() {
  testWidgets('it says the progress, the open ones and the done ones', (
    tester,
  ) async {
    await _pump(tester, [TaskStatus.done, TaskStatus.doing, TaskStatus.todo]);

    for (final text in ['50%', '2', '1 de 3', '1 em progresso']) {
      expect(find.text(text), findsOneWidget);
    }
    expect(
      find.bySemanticsLabel('1 feitas e 1 em progresso, de 3'),
      findsOneWidget,
    );
    expect(styleOf(tester, '1 em progresso')!.color, _colors.fg2);
  });

  testWidgets('with no task it says zero, and nothing under way is faint', (
    tester,
  ) async {
    await _pump(tester, const []);

    for (final text in ['0%', '0', '0 de 0', '0 em progresso']) {
      expect(find.text(text), findsOneWidget);
    }
    expect(styleOf(tester, '0 em progresso')!.color, _colors.fg3);
  });
}

Future<void> _pump(WidgetTester tester, List<TaskStatus> statuses) {
  final tasks = [
    for (final (index, status) in statuses.indexed)
      sampleTask(id: '$index').copyWith(status: status),
  ];
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: DaySummary(progress: DayProgress(tasks)),
    ),
  );
}
