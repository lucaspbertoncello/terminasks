import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/fakes/fake_day_turn.dart';

void main() {
  test('while the day turns no form of a task opens, and what is open stays; '
      'after it, one does', () {
    final container = ProviderContainer.test(
      overrides: [dayTurningProvider.overrideWith(FakeDayTurn.new)],
    );
    final layers = container.read(openLayerProvider.notifier)
      ..open(const HelpLayer());

    for (final target in const [NewTaskTarget(), TaskTarget('t1')]) {
      layers.open(TaskFormLayer(target));
      expect(container.read(openLayerProvider), isA<HelpLayer>());
    }

    endDayTurn(container);
    layers.open(const TaskFormLayer(NewTaskTarget()));
    expect(container.read(openLayerProvider), isA<TaskFormLayer>());
  });
}
