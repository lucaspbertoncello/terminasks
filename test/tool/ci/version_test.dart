import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../support/backup/data_folder.dart';

/// The bash of Git: on Windows, the first one found may be another.
final String _bash = Platform.isWindows ? _bashOfGit() : 'bash';

String _bashOfGit() {
  // <Git>/<system>/libexec/git-core
  final programs = Process.runSync('git', ['--exec-path']).stdout as String;
  return '${File(programs.trim()).parent.parent.parent.path}/bin/bash.exe';
}

/// What the script did in a push of [ref]: how it ended, what it said and what
/// it left to the steps after it.
({int code, String said, String left}) _versionOf(String ref) {
  final left = File('${newDataFolder().path}/env')..writeAsStringSync('');
  final done = Process.runSync(
    _bash,
    ['tool/ci/version.sh'],
    environment: {'GITHUB_REF': ref, 'GITHUB_ENV': left.path},
  );
  return (
    code: done.exitCode,
    said: '${done.stdout}${done.stderr}',
    left: left.readAsStringSync(),
  );
}

void main() {
  for (final (tag, version) in [('v1.2.0', '1.2.0'), ('v1.10.3', '1.10.3')]) {
    test('the tag $tag gives its number to the build and to the files', () {
      final done = _versionOf('refs/tags/$tag');

      expect(done.code, 0, reason: done.said);
      expect(
        done.left,
        'APP_VERSION=$version\n'
        'BUILD_NAME=--build-name=$version\n'
        'FILE_NAME=terminasks-$version\n',
      );
    });
  }

  for (final ref in ['refs/heads/feat/x', 'refs/pull/3/merge']) {
    test('$ref has no version: all of it is for tests', () {
      final done = _versionOf(ref);

      expect(done.code, 0, reason: done.said);
      expect(
        done.left,
        'APP_VERSION=0.0.0\n'
        'BUILD_NAME=\n'
        'FILE_NAME=terminasks-teste\n',
      );
    });
  }

  for (final tag in ['v1.2', '1.2.0', 'v1.2.0-beta', 'v01.2.0', 'v0.0.0']) {
    test('refuses the tag $tag, and leaves nothing to the next steps', () {
      final done = _versionOf('refs/tags/$tag');

      expect(done.code, 1, reason: done.said);
      expect(done.said, contains('found $tag'));
      expect(done.left, isEmpty);
    });
  }
}
