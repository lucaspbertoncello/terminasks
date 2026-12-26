@TestOn('windows')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../support/backup/data_folder.dart';
import '../../support/smoke/run_bash.dart';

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

/// Runs bash with [arguments] for a person whose home is [home], a folder of the
/// test, on GitHub or as if on the computer of that person.
({int code, String said}) _runShell(
  List<String> arguments, {
  required Directory home,
  bool isOnGitHub = false,
}) {
  return runBash(
    arguments,
    environment: {
      'HOME': home.path.replaceAll(r'\', '/'),
      if (isOnGitHub) _onGitHub: 'true',
    },
    without: {'XDG_DATA_HOME', if (!isOnGitHub) _onGitHub},
  );
}

/// How a script of Linux or Mac is called for an installer that does not exist.
List<String> _withNoInstaller(String script) {
  return ['tool/smoke/$script', 'none.package', '0.0.0', 'none'];
}

/// How the scripts of Linux and Mac delete the data of the app for tests.
const List<String> _forgetData = [
  '-euc',
  '. tool/smoke/confirm.sh; . tool/smoke/app_data.sh; . tool/smoke/scenes.sh; '
      'use_version 0.0.0; forget_data',
];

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

    for (final script in ['linux.sh', 'macos.sh']) {
      test('$script refuses to run', () {
        final done = _runShell(_withNoInstaller(script), home: folder);

        expect(done.code, 1, reason: done.said);
        expect(done.said.trim(), endsWith('it only runs on GitHub'));
      });
    }
  });

  group('on GitHub, with no installer,', () {
    for (final script in ['linux.sh', 'macos.sh']) {
      test('$script stops before it deletes the data', () {
        final home = newDataFolder();
        final data = File(
          '${home.path}/.local/share/terminasks-teste/terminasks.sqlite',
        )..createSync(recursive: true);

        final done = _runShell(
          _withNoInstaller(script),
          home: home,
          isOnGitHub: true,
        );

        expect(done.code, 1, reason: done.said);
        expect(done.said, contains('found no file none.package'));
        expect(data.existsSync(), isTrue);

        // The data was where the scripts delete it.
        _runShell(_forgetData, home: home, isOnGitHub: true);
        expect(data.existsSync(), isFalse);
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
