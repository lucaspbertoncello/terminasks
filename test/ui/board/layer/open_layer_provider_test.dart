import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';

void main() {
  test('one layer at a time: another takes its place, and closing leaves '
      'none', () {
    final container = ProviderContainer.test();
    final layers = container.read(openLayerProvider.notifier);
    expect(container.read(openLayerProvider), isNull);

    layers.open(const TaskFormLayer());
    expect(
      container.read(openLayerProvider),
      isA<TaskFormLayer>().having((form) => form.taskId, 'taskId', isNull),
    );

    layers.open(const TaskFormLayer(taskId: 't1'));
    expect(
      container.read(openLayerProvider),
      isA<TaskFormLayer>().having((form) => form.taskId, 'taskId', 't1'),
    );

    layers.close();
    expect(container.read(openLayerProvider), isNull);
  });
}
