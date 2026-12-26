import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:terminasks/domain/secrets/secret_store_failure.dart';

/// How a program ended, and what it wrote in its two outputs.
///
/// Both may have a secret: they go into no error and no log.
typedef ProgramResult = ({int exitCode, String output, String error});

/// Runs a program to its end, with [input] as all that it reads.
typedef RunProgram = Future<ProgramResult> Function(
  String program,
  List<String> arguments, {
  String? input,
});

/// How long a program may run: the system may be asking the person for the
/// password of the vault.
const Duration _longest = Duration(minutes: 2);

/// The code of the system for a file that is not there, the same in the three.
const int _notFound = 2;

/// Runs [program] for a vault, as [RunProgram] says. Any other program sees the
/// [arguments]: a secret goes in the [input].
///
/// Throws a [SecretStoreFailure] when it does not start, or does not end in 2
/// minutes. [start] is for the tests.
Future<ProgramResult> runProgram(
  String program,
  List<String> arguments, {
  String? input,
  Future<Process> Function(String program, List<String> arguments) start =
      Process.start,
}) async {
  final process = await _begin(() => start(program, arguments));
  // Both at once, and with the program running: it stops when nobody reads.
  final ends = (
    process.exitCode,
    _textOf(process.stdout),
    _textOf(process.stderr),
  ).wait;
  _give(process, input);
  try {
    final (exitCode, output, error) = await ends.timeout(_longest);
    return (exitCode: exitCode, output: output, error: error);
  } on TimeoutException {
    process.kill();
    throw const SecretStoreFailure(SecretStoreProblem.refused);
  } on ParallelWaitError<Object?, Object?> {
    // Without the error: it has what was read until then.
    throw const SecretStoreFailure(SecretStoreProblem.refused);
  }
}

/// Throws the refusal of the vault when its program ended with an [exitCode]
/// that is not of success.
void refuseUnlessZero(int exitCode) {
  if (exitCode != 0) {
    throw SecretStoreFailure(SecretStoreProblem.refused, code: exitCode);
  }
}

Future<Process> _begin(Future<Process> Function() start) async {
  try {
    return await start();
  } on ProcessException catch (error) {
    throw SecretStoreFailure(
      error.errorCode == _notFound
          ? SecretStoreProblem.missingProgram
          : SecretStoreProblem.refused,
      code: error.errorCode,
    );
  }
}

/// Writes [input] for [process] and closes: some only answer after the end.
void _give(Process process, String? input) {
  if (input != null) {
    process.stdin.add(utf8.encode(input));
  }
  // One that ends before reading it all breaks it. How it ended says the rest.
  process.stdin.close().ignore();
}

Future<String> _textOf(Stream<List<int>> output) {
  return output.transform(const Utf8Decoder(allowMalformed: true)).join();
}
