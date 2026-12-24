import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';

void main() {
  test('reads the clock of the computer at each call, in local time', () async {
    final readNow = ProviderContainer.test().read(readNowProvider);

    // A value kept from the first read would be before this one.
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final before = DateTime.now();
    final now = readNow();

    expect(now.isBefore(before), isFalse);
    expect(now.isAfter(DateTime.now()), isFalse);
    expect(now.isUtc, isFalse);
  });
}
