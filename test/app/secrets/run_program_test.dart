import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/secrets/run_program.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

import '../../support/fakes/fake_programs.dart';
import '../../support/secrets/is_secret_store_failure.dart';

void main() {
  late FakePrograms programs;

  setUp(() => programs = FakePrograms());

  /// Runs a program that does not end, and gives where its failure will be.
  List<Object> failuresOfOne() {
    final failures = <Object>[];
    runProgram('one', const [
      'argument',
    ], start: programs.start).then((_) {}, onError: failures.add).ignore();
    return failures;
  }

  testWidgets('gives the code of the program and all that it wrote in each '
      'output, as text', (tester) async {
    programs
      ..output = 'é o que escreveu\n'
      ..error = 'à parte\n';
    final result = runProgram('one', const [
      'first',
      'second',
    ], start: programs.start);
    await tester.pump();
    programs.processes.single.end(3);

    expect(await result, (
      exitCode: 3,
      output: 'é o que escreveu\n',
      error: 'à parte\n',
    ));
    expect(programs.asked, [
      ['one', 'first', 'second'],
    ]);
  });

  testWidgets('gives the program its input, letter by letter, and closes it '
      'before the program ends', (tester) async {
    runProgram(
      'one',
      const [],
      input: 'uma só linha: é ela\n',
      start: programs.start,
    ).ignore();
    await tester.pump();

    final process = programs.processes.single;
    expect(process.input, utf8.encode('uma só linha: é ela\n'));
    expect(process.isInputClosed, isTrue);
    process.end(0);
    await tester.pump();
  });

  testWidgets('without an input, the program finds it closed and empty', (
    tester,
  ) async {
    runProgram('one', const [], start: programs.start).ignore();
    await tester.pump();

    expect(programs.processes.single.input, isEmpty);
    expect(programs.processes.single.isInputClosed, isTrue);
    programs.processes.single.end(0);
    await tester.pump();
  });

  testWidgets('reads both outputs while the program runs', (tester) async {
    runProgram('one', const [], start: programs.start).ignore();
    await tester.pump();

    expect(programs.processes.single.outputsRead, 2);
    programs.processes.single.end(0);
    await tester.pump();
  });

  testWidgets('waits up to 2 minutes: the system may be asking the person for '
      'a password', (tester) async {
    final failures = failuresOfOne();
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 119999));
    expect(programs.processes.single.kills, 0);
    expect(failures, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));
    expect(programs.processes.single.kills, 1);
    expect(failures, [isVaultRefusal()]);
    programs.processes.single.end(0);
    await tester.pump();
  });

  testWidgets('leaves alone a program that ended in time', (tester) async {
    final failures = failuresOfOne();
    await tester.pump();
    programs.processes.single.end(0);
    await tester.pump(const Duration(minutes: 3));

    expect(programs.processes.single.kills, 0);
    expect(failures, isEmpty);
  });

  testWidgets('a program whose outputs break is a refusal', (tester) async {
    programs.isBroken = true;
    final failures = failuresOfOne();
    await tester.pump();
    programs.processes.single.end(0);
    await tester.pump();

    expect(failures, [isVaultRefusal()]);
  });

  testWidgets('a program that is not there is told apart', (tester) async {
    programs.missing.add('one');
    final failures = failuresOfOne();
    await tester.pump();

    expect(failures, [
      isSecretStoreFailure(SecretStoreProblem.missingProgram, code: 2),
    ]);
  });

  testWidgets('a program that the system does not let run is a refusal', (
    tester,
  ) async {
    programs.startError = 13;
    final failures = failuresOfOne();
    await tester.pump();

    expect(failures, [isVaultRefusal(code: 13)]);
  });
}
