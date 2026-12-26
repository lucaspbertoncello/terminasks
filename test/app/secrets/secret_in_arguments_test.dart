import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/secrets/linux_secret_store.dart';
import 'package:terminasks/app/secrets/mac_secret_store.dart';
import 'package:terminasks/data/backup/bucket_key_store.dart';

import '../../support/backup/example_key.dart';
import '../../support/fakes/fake_program_runs.dart';
import '../../support/fakes/fake_secret_store.dart';
import '../../support/fakes/recorded_errors.dart';

/// The key of the example, as the vault gets it.
Future<String> _packedKey() async {
  final vault = FakeSecretStore();
  await BucketKeyStore(
    vault,
    report: RecordedErrors().report,
  ).write(exampleKey);
  return vault.secret ?? fail('The key did not get to the vault');
}

void main() {
  // Any program of the computer reads the arguments of the others.
  for (final (name, storeOn) in [
    (
      'Linux',
      (FakeProgramRuns programs) {
        return LinuxSecretStore(
          name: 'terminasks-of-a-test',
          run: programs.run,
        );
      },
    ),
    (
      'the Mac',
      (FakeProgramRuns programs) {
        return MacSecretStore(name: 'terminasks-of-a-test', run: programs.run);
      },
    ),
  ]) {
    test('no program of $name gets the key in its arguments', () async {
      final packed = await _packedKey();
      final programs = FakeProgramRuns();
      final store = storeOn(programs);

      await store.write(packed);
      programs.answers.addAll([
        ended(0, output: packed),
        ended(0, output: packed),
      ]);
      await store.read();
      await store.delete();

      expect(programs.commands.length, greaterThanOrEqualTo(3));
      for (final argument in programs.commands.expand((command) => command)) {
        for (final hidden in [packed, exampleKey.secret, exampleKey.id]) {
          expect(argument.contains(hidden), isFalse);
        }
      }
      // Only the writing has it, and only in what the program reads.
      expect(programs.inputs.nonNulls.single.contains(packed), isTrue);
    });
  }
}
