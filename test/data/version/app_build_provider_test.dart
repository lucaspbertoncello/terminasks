import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/version/app_build_provider.dart';

void main() {
  test('it is a build for tests until the startup gives another', () {
    final container = ProviderContainer.test();

    expect(container.read(appBuildProvider).isTest, isTrue);
  });
}
