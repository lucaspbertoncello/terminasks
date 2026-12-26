import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/heatmap/detail/heatmap_detail.dart';
import 'package:terminasks/ui/heatmap/heat_choice_provider.dart';

import '../../support/fakes/watched_tasks_repository.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_heatmap.dart';
import '../../support/pump/pump_heatmap_tools.dart';
import '../../support/tasks/sample_task.dart';

final Finder _failure = toolsPart('failure');

void main() {
  late StreamController<List<Task>> lists;

  setUp(() {
    // The week of the open day is read too.
    lists = StreamController.broadcast();
    addTearDown(lists.close);
  });

  Future<ProviderContainer> pump(WidgetTester tester) {
    return pumpHeatmap(
      tester,
      overrides: [watchedTasksRepository(answer: () => lists.stream)],
    );
  }

  testWidgets('before the first reading there is only the bar, with no count '
      'and no failure, and it answers', (tester) async {
    await pump(tester);
    expect(toolsOnScreen(tester).year, 2026);
    expect(toolsOnScreen(tester).counts, isEmpty);
    expect(toolsOnScreen(tester).categories, hasLength(5));
    expect(_failure, findsNothing);

    await clickInHeatmap(tester, toolsPart('measure:hours'));
    await clickInHeatmap(tester, toolsPart('previousYear'));

    expect(toolsOnScreen(tester).choice.measure, HeatMeasure.hours);
    expect(toolsOnScreen(tester).year, 2025);
    expect(heatmapOnScreen(tester), isNull);
    expect(find.byType(HeatmapDetail), findsNothing);
  });

  testWidgets('a first reading that fails is told in the bar, and the next '
      'list brings the map', (tester) async {
    await pump(tester);

    lists.addError(StateError('broken'));
    await waitForDatabase(tester);
    expect(_failure, findsOneWidget);
    expect(heatmapOnScreen(tester), isNull);

    lists.add([sampleTask()]);
    await waitForDatabase(tester);
    expect(_failure, findsNothing);
    expect(heatmapOnScreen(tester)?.stats.first.note, 'de 1');
  });

  testWidgets('a later failure is told with the map as it was, what is chosen '
      'waits for the next list, and that one mends it', (tester) async {
    final container = await pump(tester);
    lists.add([sampleTask()]);
    await waitForDatabase(tester);
    final before = heatmapOnScreen(tester);
    expect(before, isNotNull);

    lists.addError(StateError('broken'));
    await waitForDatabase(tester);
    expect(_failure, findsOneWidget);
    expect(heatmapOnScreen(tester), same(before));

    await clickInHeatmap(tester, toolsPart('measure:hours'));
    await clickOnDay(tester, Day(2026, 12, 2));
    expect(container.read(heatChoiceProvider).measure, HeatMeasure.hours);
    expect(toolsOnScreen(tester).choice.measure, HeatMeasure.done);
    expect(heatmapOnScreen(tester), same(before));
    expect(_failure, findsOneWidget);

    lists.add([sampleTask()]);
    await waitForDatabase(tester);
    expect(_failure, findsNothing);
    expect(toolsOnScreen(tester).choice.measure, HeatMeasure.hours);
    expect(heatmapOnScreen(tester)?.openDay, Day(2026, 12, 2));
  });

  testWidgets('a failure stays told while another year is read', (
    tester,
  ) async {
    await pump(tester);
    lists.add([sampleTask()]);
    await waitForDatabase(tester);
    lists.addError(StateError('broken'));
    await waitForDatabase(tester);

    await clickInHeatmap(tester, toolsPart('previousYear'));
    expect(_failure, findsOneWidget);
    expect(toolsOnScreen(tester).year, 2026);

    lists.add(const []);
    await waitForDatabase(tester);
    expect(_failure, findsNothing);
    expect(toolsOnScreen(tester).year, 2025);
  });
}
