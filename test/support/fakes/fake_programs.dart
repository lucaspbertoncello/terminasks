import 'dart:async';
import 'dart:io';

import 'fake_process.dart';

/// The programs of a computer, none of which runs.
final class FakePrograms {
  /// The names of the ones that this computer does not have.
  final Set<String> missing = {};

  /// The code with which the system refuses to start any program, if it does.
  int? startError;

  /// Whether the processes that begin have broken input and outputs.
  bool isBroken = false;

  /// What the processes that begin write in their output.
  String output = '';

  /// What the processes that begin write in their output of errors.
  String error = '';

  /// While it is there, every start waits for it.
  Completer<void>? gate;

  /// Every command that somebody tried to start, in order, the missing ones
  /// too.
  final List<List<String>> asked = [];

  /// The processes that began, in order.
  final List<FakeProcess> processes = [];

  /// Starts [program], in the place of `Process.start`.
  Future<Process> start(String program, List<String> arguments) async {
    asked.add([program, ...arguments]);
    await gate?.future;
    if (missing.contains(program)) {
      throw ProcessException(program, arguments, 'No such file', 2);
    }
    if (startError case final code?) {
      throw ProcessException(program, arguments, 'Refused', code);
    }
    final process = FakeProcess(
      [program, ...arguments],
      isBroken: isBroken,
      output: output,
      error: error,
    );
    processes.add(process);
    return process;
  }
}
