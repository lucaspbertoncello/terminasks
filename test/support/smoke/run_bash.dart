import 'dart:io';

/// The bash of Git: on Windows, the first one found may be another.
final String _bash = Platform.isWindows ? _bashOfGit() : 'bash';

String _bashOfGit() {
  // <Git>/<system>/libexec/git-core
  final programs = Process.runSync('git', ['--exec-path']).stdout as String;
  return '${File(programs.trim()).parent.parent.parent.path}/bin/bash.exe';
}

/// Runs bash with [arguments], from the root of the project, and returns how it
/// ended and what it said, errors included.
///
/// It has the variables of [environment] on top of the ones of the test, and
/// none of [without].
({int code, String said}) runBash(
  List<String> arguments, {
  Map<String, String> environment = const {},
  Set<String> without = const {},
}) {
  final variables = {...Platform.environment, ...environment}
    ..removeWhere((name, _) => without.contains(name));
  final done = Process.runSync(
    _bash,
    arguments,
    environment: variables,
    includeParentEnvironment: false,
  );
  return (code: done.exitCode, said: '${done.stdout}${done.stderr}');
}
