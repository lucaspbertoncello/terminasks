import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';

import '../../../support/fakes/recorded_errors.dart';

void main() {
  test('there is a single queue for the whole app', () {
    final container = ProviderContainer.test();

    expect(
      container.read(writeQueueProvider),
      same(container.read(writeQueueProvider)),
    );
  });

  test('a write that fails is told where the startup says', () async {
    final errors = RecordedErrors();
    final container = ProviderContainer.test(
      overrides: [reportErrorProvider.overrideWithValue(errors.report)],
    );
    final failure = Exception('disk full');

    await expectLater(
      container.read(writeQueueProvider).run<void>(() => throw failure),
      throwsA(same(failure)),
    );

    expect(errors.errors, [failure]);
  });
}
