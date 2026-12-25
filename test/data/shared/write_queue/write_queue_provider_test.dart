import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';

void main() {
  test('there is a single queue for the whole app', () {
    final container = ProviderContainer.test();

    expect(
      container.read(writeQueueProvider),
      same(container.read(writeQueueProvider)),
    );
  });
}
