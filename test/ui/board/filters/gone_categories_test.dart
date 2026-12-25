import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/fakes/fake_settings_repository.dart';
import '../../../support/look/today_scene.dart';

BoardFilter _choosing(List<String> categoryIds) {
  return categoryIds.fold(
    BoardFilter.empty,
    (filter, id) => filter.toggled(FilterFacet.category, id),
  );
}

Future<ProviderContainer> _sceneWith(BoardFilter filter) {
  final scene = todayScene();
  return boardContainer(
    categories: scene.categories,
    tasks: scene.tasks,
    filter: filter,
  );
}

Future<String?> _savedIn(ProviderContainer container) {
  return container
      .read(settingsRepositoryProvider)
      .read(SettingKey.boardFilter);
}

void main() {
  test('a chosen category that is deleted leaves the filter, here and in what '
      'is saved', () async {
    final container = await _sceneWith(
      _choosing(['pes', 'sau', noCategoryCode]),
    );
    await boardLoaded(container);
    container.read(boardFilterProvider.notifier).search('a');

    final database = container.read(appDatabaseProvider);
    await (database.delete(
      database.categoriesTable,
    )..where((row) => row.id.equals('pes'))).go();
    await pumpEventQueue();

    final kept = _choosing(['sau', noCategoryCode]);
    expect(container.read(boardFilterProvider), kept.withText('a'));
    expect(await _savedIn(container), saveFilter(kept));
  });

  test('one that is already gone never leaves the board empty', () async {
    final container = await _sceneWith(_choosing(['gone']));
    final shown = <int>[];
    container.listen(boardProvider, (_, board) {
      if (board.value case final view?) {
        shown.add(view.shownCount);
      }
    });

    await boardLoaded(container);
    await pumpEventQueue();

    expect(shown, [12]);
    expect(container.read(boardFilterProvider), BoardFilter.empty);
    expect(await _savedIn(container), saveFilter(BoardFilter.empty));
  });

  test('categories that take nothing from the filter save nothing', () async {
    final container = await _sceneWith(_choosing(['pes']));
    await container
        .read(settingsRepositoryProvider)
        .write(SettingKey.boardFilter, 'not a filter');

    await boardLoaded(container);
    await container
        .read(categoriesRepositoryProvider)
        .add(Category(id: 'gar', name: 'Jardim', color: CategoryColor.green));
    await pumpEventQueue();

    expect(container.read(categoriesProvider).value, hasLength(6));
    expect(container.read(boardFilterProvider), _choosing(['pes']));
    expect(await _savedIn(container), 'not a filter');
  });

  group('with the categories told by the test', () {
    late StreamController<List<Category>> categories;

    setUp(() => categories = StreamController());
    tearDown(() => categories.close());

    ProviderContainer containerWith(FakeSettingsRepository settings) {
      return ProviderContainer.test(
        overrides: [
          initialFilterProvider.overrideWithValue(_choosing(['pes'])),
          categoriesProvider.overrideWith((ref) => categories.stream),
          settingsRepositoryProvider.overrideWithValue(settings),
        ],
      );
    }

    test('nothing leaves the filter while they load or fail', () async {
      final settings = FakeSettingsRepository();
      final container = containerWith(settings)
        ..listen(boardFilterProvider, (_, _) {});
      expect(container.read(boardFilterProvider), _choosing(['pes']));

      categories.addError(Exception('locked'));
      await pumpEventQueue();

      expect(container.read(boardFilterProvider), _choosing(['pes']));
      expect(settings.written, isEmpty);
    });

    test('one that went while nobody watched the filter leaves it when '
        'somebody does', () async {
      final container = containerWith(FakeSettingsRepository())
        ..listen(categoriesProvider, (_, _) {});
      container.read(boardFilterProvider);

      categories.add([]);
      await pumpEventQueue();
      container.listen(boardFilterProvider, (_, _) {});

      expect(container.read(boardFilterProvider), BoardFilter.empty);
    });

    test('says so when the filter without it cannot be saved', () async {
      final container = containerWith(
        FakeSettingsRepository(failure: Exception('disk full')),
      )..listen(boardFilterProvider, (_, _) {});

      categories.add([]);
      await pumpEventQueue();

      expect(container.read(boardFilterProvider), BoardFilter.empty);
      expect(
        container.read(statusMessageProvider)?.text,
        'não consegui salvar os filtros',
      );
    });
  });
}
