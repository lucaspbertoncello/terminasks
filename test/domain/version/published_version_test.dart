import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/version/app_version.dart';
import 'package:terminasks/domain/version/published_version.dart';

import '../../support/version/outside_addresses.dart';
import '../../support/version/sample_answer.dart';

/// The title that the answer named [name] gives.
String? _titleOf(String? name) {
  return PublishedVersion.fromAnswer(sampleAnswer(name: name))?.title;
}

void main() {
  test('the addresses are the ones of the repository of the app', () {
    expect(
      releasesPage,
      'https://github.com/lucaspbertoncello/terminasks/releases/',
    );
    expect(
      latestVersionAddress,
      'https://api.github.com/repos/lucaspbertoncello/terminasks/releases/latest',
    );
  });

  group('PublishedVersion.fromAnswer', () {
    test('reads the number and the title of a version', () {
      final published = PublishedVersion.fromAnswer(sampleAnswer());

      expect(published?.version, const AppVersion(1, 2, 0));
      expect(published?.title, 'o mapa de calor do ano');
    });

    for (final (what, json) in <(String, Object?)>[
      ('nothing', null),
      ('a text', 'v1.2.0'),
      ('a number', 12),
      ('a list in the place of the object', [sampleAnswer()]),
    ]) {
      test('refuses $what', () {
        expect(PublishedVersion.fromAnswer(json), isNull);
      });
    }

    for (final field in ['tag_name', 'name', 'html_url', 'assets']) {
      test('refuses an answer without $field', () {
        final json = sampleAnswer()..remove(field);

        expect(PublishedVersion.fromAnswer(json), isNull);
      });
    }

    for (final (field, value) in <(String, Object?)>[
      ('tag_name', 120),
      ('tag_name', null),
      ('name', 120),
      ('html_url', 120),
      ('html_url', null),
      ('assets', null),
      ('assets', 'none'),
      ('assets', <String, Object?>{}),
      ('assets', ['a file']),
      ('assets', [<String, Object?>{}]),
      (
        'assets',
        [
          <String, Object?>{'browser_download_url': 120},
        ],
      ),
    ]) {
      test('refuses $value as $field', () {
        final json = sampleAnswer()..[field] = value;

        expect(PublishedVersion.fromAnswer(json), isNull);
      });
    }

    for (final tag in [
      '1.2.0',
      'V1.2.0',
      'vv1.2.0',
      'x1.2.0',
      'v1.2',
      'v1.2.0-beta',
      'v',
      '',
    ]) {
      test('refuses the tag "$tag"', () {
        expect(PublishedVersion.fromAnswer(sampleAnswer(tag: tag)), isNull);
      });
    }

    for (final page in [
      ...outsideAddresses,
      '',
      'http://github.com/lucaspbertoncello/terminasks/releases/x',
      'https://github.com/lucaspbertoncello/terminasks/releasesx/y',
      ' $samplePage',
    ]) {
      test('refuses the page "${page.replaceAll('\n', r'\n')}"', () {
        expect(PublishedVersion.fromAnswer(sampleAnswer(page: page)), isNull);
      });
    }
  });

  group('the title', () {
    test('has no space at its ends', () {
      expect(_titleOf('  o mapa  '), 'o mapa');
    });

    for (final name in ['o mapa\nmais', ' \no mapa \r\nmais', 'o mapa\rmais']) {
      test('of "${name.replaceAll('\n', r'\n').replaceAll('\r', r'\r')}" '
          'is one line', () {
        expect(_titleOf(name), 'o mapa');
      });
    }

    for (final name in [null, '', '   ', 'v1.2.0', '1.2.0', ' v1.2.0 ']) {
      test('is none for the name "$name", and the version still counts', () {
        final published = PublishedVersion.fromAnswer(sampleAnswer(name: name));

        expect(published?.version, const AppVersion(1, 2, 0));
        expect(published?.title, isNull);
      });
    }

    test('stays when it says more than the number', () {
      expect(_titleOf('1.2.0: o mapa'), '1.2.0: o mapa');
    });
  });

  group('PublishedVersion', () {
    PublishedVersion? read(Map<String, Object?> json) {
      return PublishedVersion.fromAnswer(json);
    }

    test('is equal to another one with the same things', () {
      final published = read(sampleAnswer());

      expect(published, read(sampleAnswer()));
      expect(published.hashCode, read(sampleAnswer()).hashCode);
    });

    for (final (what, other) in [
      ('number', sampleAnswer(tag: 'v1.3.0')),
      ('title', sampleAnswer(name: 'outra')),
      ('page', sampleAnswer(page: '${releasesPage}tag/outra')),
      ('installer of Windows', sampleAnswer(files: [linuxInstaller])),
      ('installer of Linux', sampleAnswer(files: [windowsInstaller])),
      (
        'installer of macOS',
        sampleAnswer(files: [windowsInstaller, linuxInstaller, macosInstaller]),
      ),
    ]) {
      test('is not equal to one with another $what', () {
        expect(read(sampleAnswer()), isNot(read(other)));
      });
    }
  });
}
