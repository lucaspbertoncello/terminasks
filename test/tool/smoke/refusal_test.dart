@TestOn('windows')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../support/backup/data_folder.dart';

/// What says that a script is running on GitHub.
const String _onGitHub = 'GITHUB_ACTIONS';

/// Where windows.ps1 is told to keep the photos. No computer has this drive: a
/// script that refuses nothing stops there, and names it, before it opens the
/// app or forgets the place of its window.
const String _drive = 'nowhere';
const String _noFolder = '$_drive:\\shots';

/// Runs a script of `tool/smoke/`, on GitHub or as if on the computer of a
/// person, and returns how it ended and what it said.
///
/// The app it looks for keeps its data in [data], a folder of the test.
({int code, String said}) _run(
  String script,
  List<String> arguments, {
  required Directory data,
  bool isOnGitHub = false,
}) {
  final environment = {
    ...Platform.environment,
    'APPDATA': data.path,
    'LOCALAPPDATA': data.path,
  }..remove(_onGitHub);
  final done = Process.runSync(
    'powershell',
    [
      ...['-NoProfile', '-ExecutionPolicy', 'Bypass'],
      ...['-File', 'tool/smoke/$script', ...arguments],
    ],
    environment: {...environment, if (isOnGitHub) _onGitHub: 'true'},
    includeParentEnvironment: false,
  );
  return (code: done.exitCode, said: '${done.stdout}');
}

/// Makes a program that does nothing, with the number of [version].
String _programOf(String version, Directory folder) {
  final path = '${folder.path}\\app-$version.exe';
  final done = Process.runSync('powershell', [
    '-NoProfile',
    '-Command',
    "Add-Type -OutputType ConsoleApplication -OutputAssembly '$path' "
        "-TypeDefinition '[assembly: System.Reflection."
        'AssemblyInformationalVersion("$version")] '
        "class App { static void Main() {} }'",
  ]);
  expect(File(path).existsSync(), isTrue, reason: '${done.stderr}');
  return path;
}

void main() {
  group('outside GitHub', () {
    late Directory folder;

    setUp(() => folder = newDataFolder());

    for (final (script, arguments) in [
      ('installer.ps1', ['-Setup', 'none.exe', '-Version', '0.0.0']),
      (
        'side_by_side.ps1',
        ['-Real', 'none.exe', '-RealVersion', '9.9.9', '-Test', 'none.exe'],
      ),
    ]) {
      test('$script refuses to run', () {
        final done = _run(script, arguments, data: folder);

        expect(done.code, 1);
        expect(done.said, contains('only runs on GitHub'));
      });
    }
  });

  group('windows.ps1', () {
    late Directory folder;

    setUp(() => folder = newDataFolder());

    ({int code, String said}) open(String version, {required bool isOnGitHub}) {
      final app = _programOf(version, folder);
      return _run(
        'windows.ps1',
        ['-Exe', app, '-Shots', _noFolder],
        data: folder,
        isOnGitHub: isOnGitHub,
      );
    }

    test('refuses a published version on the computer of a person', () {
      final done = open('1.2.0', isOnGitHub: false);

      expect(done.code, 1);
      expect(
        done.said,
        contains('version 1.2.0: expected a build for tests, 0.0.0'),
      );
    });

    test('takes a build for tests on the computer of a person', () {
      final done = open('0.0.0', isOnGitHub: false);

      expect(done.said, contains(_drive));
    });

    test('takes a published version on GitHub', () {
      final done = open('1.2.0', isOnGitHub: true);

      expect(done.said, contains(_drive));
    });
  });
}
