import 'dart:io';

/// Runs [command] in Windows PowerShell, from the root of the project, and
/// returns how it ended and what it said.
({int code, String said, String error}) runPowerShell(String command) {
  final done = Process.runSync('powershell', [
    ...['-NoProfile', '-ExecutionPolicy', 'Bypass'],
    ...['-Command', command],
  ]);
  return (code: done.exitCode, said: '${done.stdout}', error: '${done.stderr}');
}
