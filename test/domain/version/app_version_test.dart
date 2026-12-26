import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/version/app_version.dart';

/// More digits than an integer holds.
const String _tooLong = '99999999999999999999';

void main() {
  group('AppVersion.tryParse', () {
    for (final (text, major, minor, patch) in [
      ('1.2.0', 1, 2, 0),
      ('10.0.3', 10, 0, 3),
      ('0.0.0', 0, 0, 0),
    ]) {
      test('reads $text', () {
        final version = AppVersion.tryParse(text);

        expect(
          (version?.major, version?.minor, version?.patch),
          (major, minor, patch),
        );
      });
    }

    for (final text in [
      '',
      '1',
      '1.2',
      '1.2.0.4',
      '1.2.',
      '1..0',
      '1.2.x',
      '1.-2.0',
      '1,2,0',
      '1.2.0+3',
      '1.2.0-beta',
      'v1.2.0',
      '01.2.0',
      '1.02.0',
      '1.2.00',
      ' 1.2.0',
      '1.2.0 ',
      '1.2.0\n',
      '$_tooLong.2.0',
      '1.$_tooLong.0',
      '1.2.$_tooLong',
    ]) {
      test('refuses "${text.replaceAll('\n', r'\n')}"', () {
        expect(AppVersion.tryParse(text), isNull);
      });
    }
  });

  group('AppVersion', () {
    test('is equal to another one with the same number', () {
      final version = AppVersion.tryParse('1.2.3');

      expect(version, const AppVersion(1, 2, 3));
      expect(version.hashCode, const AppVersion(1, 2, 3).hashCode);
    });

    for (final other in [
      const AppVersion(9, 2, 3),
      const AppVersion(1, 9, 3),
      const AppVersion(1, 2, 9),
    ]) {
      test('is not equal to $other', () {
        expect(AppVersion.tryParse('1.2.3'), isNot(other));
      });
    }

    for (final (lower, higher) in const [
      (AppVersion(1, 9, 9), AppVersion(1, 10, 0)),
      (AppVersion(1, 2, 3), AppVersion(1, 2, 4)),
      (AppVersion(1, 2, 9), AppVersion(1, 3, 0)),
      (AppVersion(1, 99, 99), AppVersion(2, 0, 0)),
      (AppVersion(9, 0, 0), AppVersion(10, 0, 0)),
    ]) {
      test('$higher comes after $lower', () {
        expect(lower.compareTo(higher), isNegative);
        expect(higher.compareTo(lower), isPositive);
      });
    }

    test('comes neither before nor after the same number', () {
      expect(const AppVersion(1, 2, 3).compareTo(const AppVersion(1, 2, 3)), 0);
    });

    test('is written as it is read', () {
      expect(const AppVersion(1, 2, 0).toString(), '1.2.0');
      expect(const AppVersion(10, 0, 3).toString(), '10.0.3');
    });
  });
}
