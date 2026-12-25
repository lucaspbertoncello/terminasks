import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/shell/app_mode_provider.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';

import '../../support/tasks/sample_task.dart';

void main() {
  test('the mode follows what is open over the board', () {
    final container = ProviderContainer.test();
    final layers = container.read(openLayerProvider.notifier);
    AppMode mode() => container.read(appModeProvider);
    expect(mode(), AppMode.normal);

    layers.open(const TaskFormLayer());
    expect(mode(), AppMode.insert);
    layers.open(const HelpLayer());
    expect(mode(), AppMode.help);
    layers.open(const MonthCalendarLayer());
    expect(mode(), AppMode.normal);
    layers.open(DeleteQuestionLayer(sampleTask()));
    expect(mode(), AppMode.normal);
    layers.close();
    expect(mode(), AppMode.normal);
  });

  test('the modes are named as the status bar shows them', () {
    expect(
      [for (final mode in AppMode.values) mode.label],
      ['NORMAL', 'INSERIR', 'AJUDA', 'MOVER'],
    );
  });
}
