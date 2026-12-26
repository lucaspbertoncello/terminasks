import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/secrets/run_program.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

import '../../support/secrets/is_secret_store_failure.dart';

/// More than the system holds between two programs: whoever does not read while
/// the other writes stops there.
final String _long = 'a line of the test\n' * 20000;

void main() {
  // `sort` and `hostname` are in the three systems.
  test(
    'a long input goes through a real program and comes back whole',
    () async {
      final result = await runProgram('sort', const [], input: _long);

      expect(result.exitCode, 0);
      expect(const LineSplitter().convert(result.output), hasLength(20000));
      expect(result.error, isEmpty);
    },
  );

  test(
    'a real program that does not read its input ends all the same',
    () async {
      final result = await runProgram('hostname', const [], input: _long);

      expect(result.exitCode, 0);
      expect(result.output.trim().isNotEmpty, isTrue);
    },
  );

  test('a program that no system has is told apart', () async {
    await expectLater(
      runProgram('terminasks-has-no-such-program', const []),
      throwsA(isSecretStoreFailure(SecretStoreProblem.missingProgram, code: 2)),
    );
  });
}
