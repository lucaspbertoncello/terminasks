import 'package:terminasks/app/secrets/run_program.dart';

/// Runs of programs that never happen: each one gets the answer of the test.
final class FakeProgramRuns {
  /// The answers to the next runs, in order. Without one, the program ends well
  /// and writes nothing.
  final List<ProgramResult> answers = [];

  /// Each program that was run, with its arguments, in order.
  final List<List<String>> commands = [];

  /// All that each one had to read, in order, or null.
  final List<String?> inputs = [];

  /// Runs [program], in the place of `runProgram`.
  Future<ProgramResult> run(
    String program,
    List<String> arguments, {
    String? input,
  }) async {
    commands.add([program, ...arguments]);
    inputs.add(input);
    return answers.isEmpty ? ended(0) : answers.removeAt(0);
  }
}

/// A program that ended with [exitCode], and what it wrote.
ProgramResult ended(int exitCode, {String output = '', String error = ''}) {
  return (exitCode: exitCode, output: output, error: error);
}
