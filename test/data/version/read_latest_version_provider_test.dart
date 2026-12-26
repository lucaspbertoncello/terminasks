import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/version/read_latest_version_provider.dart';

void main() {
  test(
    'answers that there is none until the startup gives the real one',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(await container.read(readLatestVersionProvider)(), isNull);
    },
  );
}
