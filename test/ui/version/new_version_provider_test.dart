import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/version/app_build_provider.dart';
import 'package:terminasks/data/version/read_latest_version_provider.dart';
import 'package:terminasks/domain/version/app_build.dart';
import 'package:terminasks/domain/version/published_version.dart';
import 'package:terminasks/ui/version/new_version_provider.dart';

import '../../support/version/fake_version_question.dart';
import '../../support/version/sample_published.dart';

/// What the app of [build] tells to download, when the [question] is its own.
Future<PublishedVersion?> _toldBy(
  AppBuild build,
  FakeVersionQuestion question,
) {
  final container = ProviderContainer.test(
    overrides: [
      appBuildProvider.overrideWithValue(build),
      readLatestVersionProvider.overrideWithValue(question.ask),
    ],
  );
  container.listen(newVersionProvider, (_, _) {});
  return container.read(newVersionProvider.future);
}

void main() {
  test('a build for tests tells nothing, and asks nothing', () async {
    final question = FakeVersionQuestion.answered(publishedSample());

    expect(await _toldBy(const AppBuild.test(), question), isNull);
    expect(question.asks, 0);
  });

  for (final (installed, last, isTold) in [
    ('1.1.0', 'v1.2.0', true),
    ('1.9.0', 'v1.10.0', true),
    ('1.2.0', 'v1.2.0', false),
    ('1.3.0', 'v1.2.0', false),
  ]) {
    test('with $installed installed and $last published, it '
        '${isTold ? 'tells it' : 'tells nothing'}', () async {
      final published = publishedSample(tag: last);
      final question = FakeVersionQuestion.answered(published);

      final told = await _toldBy(AppBuild.named(installed), question);

      expect(told, isTold ? published : isNull);
      expect(question.asks, 1);
    });
  }

  test('without an answer it tells nothing', () async {
    final question = FakeVersionQuestion.answered(null);

    expect(await _toldBy(AppBuild.named('1.1.0'), question), isNull);
  });
}
