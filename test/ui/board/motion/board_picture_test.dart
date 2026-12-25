import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';

import '../../../support/database/board_container.dart';
import '../../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);

void main() {
  late ProviderContainer container;
  late List<BoardPicture> pictures;

  setUp(() async {
    container = await boardContainer(
      tasks: [
        sampleTask(),
        sampleTask(id: 't2').copyWith(day: Day(2026, 12, 25)),
      ],
    );
    pictures = [];
    container.listen(boardPictureProvider, (_, next) => pictures.add(next));
  });

  test('has no columns while they load', () {
    expect(container.read(boardPictureProvider), (
      day: _today,
      filter: BoardFilter.empty,
      columns: null,
    ));
  });

  test('has the columns of the open day once they are read', () async {
    await boardLoaded(container);

    final picture = container.read(boardPictureProvider);

    expect(picture.day, _today);
    expect(picture.columns, container.read(boardProvider).value?.columns);
    expect(picture.columns?.first.tasks, [sampleTask()]);
  });

  test(
    'another day and another filter come with their columns, at once',
    () async {
      await boardLoaded(container);
      pictures.clear();

      container.read(openDayProvider.notifier).open(Day(2026, 12, 25));
      await pumpEventQueue();
      container.read(boardFilterProvider.notifier).search('nada disso');
      await pumpEventQueue();

      expect(pictures, hasLength(2));
      final [another, searched] = pictures;
      expect(another.day, Day(2026, 12, 25));
      expect(another.columns?.first.tasks.single.id, 't2');
      expect(searched.filter, BoardFilter.empty.withText('nada disso'));
      expect(searched.columns?.first.tasks, isEmpty);
    },
  );
}
