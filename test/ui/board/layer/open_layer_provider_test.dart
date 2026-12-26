import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

void main() {
  test('one layer at a time: another takes its place, and closing leaves '
      'none', () {
    final container = ProviderContainer.test();
    final layers = container.read(openLayerProvider.notifier);
    expect(container.read(openLayerProvider), isNull);

    layers.open(const TaskFormLayer(NewTaskTarget()));
    expect(
      container.read(openLayerProvider),
      isA<TaskFormLayer>().having(
        (form) => form.target,
        'target',
        const NewTaskTarget(),
      ),
    );

    layers.open(const TaskFormLayer(TaskTarget('t1')));
    expect(
      container.read(openLayerProvider),
      isA<TaskFormLayer>().having(
        (form) => form.target,
        'target',
        const TaskTarget('t1'),
      ),
    );

    layers.close();
    expect(container.read(openLayerProvider), isNull);
  });

  test('opening one closes the list of a filter', () {
    final container = ProviderContainer.test();
    container.read(openFacetProvider.notifier).open(FilterFacet.priority);

    container.read(openLayerProvider.notifier).open(const HelpLayer());

    expect(container.read(openFacetProvider), isNull);
  });
}
