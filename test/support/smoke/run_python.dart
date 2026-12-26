import 'dart:io';

/// Runs a Python script with [arguments], from the root of the project, as the
/// scripts of `tool/smoke/` do, and returns how it ended and what it said.
({int code, String said, String error}) runPython(List<String> arguments) {
  final done = Process.runSync(Platform.isWindows ? 'python' : 'python3', [
    '-I',
    ...arguments,
  ]);
  return (
    code: done.exitCode,
    said: '${done.stdout}'.trim(),
    error: '${done.stderr}',
  );
}
