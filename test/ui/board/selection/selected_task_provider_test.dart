import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../../support/fakes/fake_settings_repository.dart';

ProviderContainer _container() {
  return ProviderContainer.test(
    overrides: [
      initialFilterProvider.overrideWithValue(BoardFilter.empty),
      categoriesProvider.overrideWith((ref) => Stream.value(<Category>[])),
      settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
    ],
  );
}

void main() {
  test('starts with none, keeps the last one chosen, and may be cleared', () {
    final container = _container();
    final selection = container.read(selectedTaskProvider.notifier);
    expect(container.read(selectedTaskProvider), isNull);

    selection
      ..select('t1')
      ..select('t2');
    expect(container.read(selectedTaskProvider), 't2');

    selection.clear();
    expect(container.read(selectedTaskProvider), isNull);
  });

  for (final isWatched in [true, false]) {
    for (final (name, change) in [
      (
        'an option',
        (BoardFilterNotifier filter) =>
            filter.toggle(FilterFacet.status, 'todo'),
      ),
      ('the words', (BoardFilterNotifier filter) => filter.search('ceia')),
    ]) {
      test('falls when $name of the filter changes, '
          '${isWatched ? 'watched' : 'with nobody watching'}', () {
        final container = _container();
        if (isWatched) {
          container.listen(selectedTaskProvider, (_, _) {});
        }
        container.read(selectedTaskProvider.notifier).select('t1');

        change(container.read(boardFilterProvider.notifier));
        expect(container.read(selectedTaskProvider), isNull);

        container.read(selectedTaskProvider.notifier).select('t2');
        expect(container.read(selectedTaskProvider), 't2');
      });
    }
  }

  test('one chosen right after the filter changed stays', () async {
    final container = _container()..listen(selectedTaskProvider, (_, _) {});

    container.read(boardFilterProvider.notifier).search('ceia');
    container.read(selectedTaskProvider.notifier).select('t1');
    await pumpEventQueue();

    expect(container.read(selectedTaskProvider), 't1');
  });

  test('stays when the filter is given what it already has', () async {
    final container = _container()..listen(selectedTaskProvider, (_, _) {});
    container.read(selectedTaskProvider.notifier).select('t1');

    container.read(boardFilterProvider.notifier).search('');
    await pumpEventQueue();

    expect(container.read(selectedTaskProvider), 't1');
  });
}
