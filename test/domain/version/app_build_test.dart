import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/version/app_build.dart';
import 'package:terminasks/domain/version/app_version.dart';

void main() {
  for (final (name, version) in [
    ('1.2.0', const AppVersion(1, 2, 0)),
    ('1.0.0', const AppVersion(1, 0, 0)),
    ('0.1.0', const AppVersion(0, 1, 0)),
    ('0.0.1', const AppVersion(0, 0, 1)),
  ]) {
    test('$name is a published version, with the real data', () {
      final build = AppBuild.named(name);

      expect(build.version, version);
      expect(build.isTest, isFalse);
      expect(build.dataName, 'terminasks');
      expect(build.bucketFolder, 'terminasks/');
    });
  }

  for (final name in [null, '', '0.0.0', '1.2', '1.2.0-beta', '1.2.0+3']) {
    test('"$name" is a build for tests, with data of its own', () {
      final build = AppBuild.named(name);

      expect(build.version, isNull);
      expect(build.isTest, isTrue);
      expect(build.dataName, 'terminasks-teste');
      expect(build.bucketFolder, 'terminasks/teste/');
    });
  }

  test('a build for tests needs no name', () {
    const build = AppBuild.test();

    expect(build.version, isNull);
    expect(build.isTest, isTrue);
    expect(build.dataName, 'terminasks-teste');
  });
}
