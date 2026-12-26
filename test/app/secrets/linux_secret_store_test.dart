import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/secrets/linux_secret_store.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

import '../../support/fakes/fake_program_runs.dart';
import '../../support/secrets/is_secret_store_failure.dart';

const String _name = 'terminasks-of-a-test';
const String _text = 'a_text-of-a-test==';

const List<String> _search = [
  'secret-tool',
  'search',
  '--unlock',
  'application',
  _name,
];
const List<String> _clear = ['secret-tool', 'clear', 'application', _name];

void main() {
  late FakeProgramRuns programs;
  late LinuxSecretStore store;

  setUp(() {
    programs = FakeProgramRuns();
    store = LinuxSecretStore(name: _name, run: programs.run);
  });

  test(
    'gives the text to the program by its input, letter by letter',
    () async {
      await store.write(_text);

      expect(programs.commands, [
        ['secret-tool', 'store', '--label=$_name', 'application', _name],
      ]);
      expect(programs.inputs, [_text]);
    },
  );

  test('a program that does not keep the text is a refusal', () async {
    programs.answers.add(ended(1, error: _text));

    await expectLater(store.write(_text), throwsA(isVaultRefusal(code: 1)));
  });

  test('reads the text as the program writes it', () async {
    programs.answers.add(ended(0, output: _text));

    expect(await store.read(), _text);
    expect(programs.commands, [
      ['secret-tool', 'lookup', 'application', _name],
    ]);
    expect(programs.inputs, [null]);
  });

  test('a warning beside the text does not hide it', () async {
    programs.answers.add(ended(0, output: _text, error: 'a warning'));

    expect(await store.read(), _text);
  });

  test('a program that ends with 1 and says nothing found no text', () async {
    programs.answers.add(ended(1));

    expect(await store.read(), isNull);
  });

  for (final (name, answer) in [
    ('ends with 1 and tells an error', ended(1, error: 'an error')),
    ('ends with another code', ended(2)),
    ('is closed by the system', ended(-15)),
  ]) {
    test('a reading that $name is a refusal', () async {
      programs.answers.add(answer);

      await expectLater(
        store.read(),
        throwsA(isVaultRefusal(code: answer.exitCode)),
      );
    });
  }

  group('deleting', () {
    test('ends in the search when it finds nothing', () async {
      programs.answers.add(ended(0));

      await store.delete();

      expect(programs.commands, [_search]);
    });

    for (final (name, answer) in [
      ('finds the text', ended(0, output: _text)),
      ('only tells an error', ended(0, error: 'an error')),
    ]) {
      test('clears when the search $name', () async {
        programs.answers.addAll([answer, ended(0)]);

        await store.delete();

        expect(programs.commands, [_search, _clear]);
        expect(programs.inputs, [null, null]);
      });
    }

    test(
      'is a refusal when the search does not end well, and clears nothing',
      () async {
        programs.answers.addAll([ended(1), ended(0)]);

        await expectLater(store.delete(), throwsA(isVaultRefusal(code: 1)));
        expect(programs.commands, [_search]);
      },
    );

    test('is a refusal when the text is there and the program ends with 1, '
        'silent', () async {
      programs.answers.addAll([ended(0, output: _text), ended(1)]);

      await expectLater(store.delete(), throwsA(isVaultRefusal(code: 1)));
    });
  });

  test('a computer without the program tells it in every call', () async {
    final without = LinuxSecretStore(
      name: _name,
      run: (program, arguments, {input}) async =>
          throw const SecretStoreFailure(SecretStoreProblem.missingProgram),
    );
    final isMissing = throwsA(
      isSecretStoreFailure(SecretStoreProblem.missingProgram),
    );

    await expectLater(without.read(), isMissing);
    await expectLater(without.write(_text), isMissing);
    await expectLater(without.delete(), isMissing);
  });
}
