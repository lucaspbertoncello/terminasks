import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';

void main() {
  test('each call gives another id', () {
    final create = ProviderContainer.test().read(newIdProvider);

    expect(create(), hasLength(36));
    expect(create(), isNot(create()));
  });
}
