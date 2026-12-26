import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/heatmap/heatmap_provider.dart';

import '../../../support/database/heatmap_container.dart';

/// Changing it makes the categories be read again.
final _again = NotifierProvider<_Again, int>(_Again.new);

final class _Again extends Notifier<int> {
  @override
  int build() => 0;

  void read() => state++;
}

void main() {
  for (final (name, provider)
      in <(String, ProviderListenable<AsyncValue<Object?>>)>[
        ('board', boardProvider),
        ('agenda', agendaProvider),
        ('heatmap', heatmapProvider),
      ]) {
    test('the $name is loading while a reading comes again, with the old '
        'value still at hand', () async {
      final container = await heatmapContainer(
        overrides: [
          categoriesProvider.overrideWith((ref) {
            ref.watch(_again);
            return Stream.value(const <Category>[]);
          }),
        ],
      );
      final watched = container.listen(provider, (_, _) {});
      await pumpEventQueue();
      expect(watched.read(), isA<AsyncData<Object?>>());

      container.read(_again.notifier).read();

      expect(container.read(categoriesProvider).hasValue, isTrue);
      expect(watched.read(), isA<AsyncLoading<Object?>>());
      await pumpEventQueue();
      expect(watched.read(), isA<AsyncData<Object?>>());
    });
  }
}
