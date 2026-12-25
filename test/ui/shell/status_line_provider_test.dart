import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/shell/status_line_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/tasks/sample_task.dart';

const Duration _long = Duration(hours: 1);

void main() {
  late ProviderContainer container;
  late List<String> announced;

  String? line() => container.read(statusLineProvider)?.text;

  setUp(() {
    announced = [];
    container = ProviderContainer.test(
      overrides: [announceProvider.overrideWithValue(announced.add)],
    );
  });

  test('it is the message of the bar, or nothing', () {
    expect(line(), isNull);

    container
        .read(statusMessageProvider.notifier)
        .show('salvo', duration: _long);

    expect(line(), 'salvo');
  });

  test('the question takes the place of the message while it is open', () {
    container
        .read(statusMessageProvider.notifier)
        .show('salvo', duration: _long);
    final layers = container.read(openLayerProvider.notifier)
      ..open(DeleteQuestionLayer(sampleTask()));

    expect(line(), startsWith('excluir "Regar as plantas"?'));
    expect(container.read(statusLineProvider)?.kind, StatusMessageKind.failure);

    layers.close();
    expect(line(), 'salvo');
  });

  test('another layer does not take the place of the message', () {
    container
        .read(statusMessageProvider.notifier)
        .show('salvo', duration: _long);

    container.read(openLayerProvider.notifier).open(const HelpLayer());

    expect(line(), 'salvo');
  });

  test('it announces nothing itself', () {
    container
        .read(openLayerProvider.notifier)
        .open(DeleteQuestionLayer(sampleTask()));
    line();

    expect(announced, isEmpty);
  });
}
