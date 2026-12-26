import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/secrets/mac_secret_store.dart';

import '../../support/fakes/fake_program_runs.dart';
import '../../support/secrets/is_secret_store_failure.dart';

const String _name = 'terminasks-of-a-test';
const String _text = 'a_text-of-a-test==';

void main() {
  late FakeProgramRuns programs;
  late MacSecretStore store;

  setUp(() {
    programs = FakeProgramRuns();
    store = MacSecretStore(name: _name, run: programs.run);
  });

  test('gives the text to the program by its input, in one whole line, letter '
      'by letter', () async {
    await store.write(_text);

    expect(programs.commands, [
      ['security', '-i'],
    ]);
    expect(programs.inputs, [
      'add-generic-password -U -a terminasks-of-a-test '
          '-s terminasks-of-a-test -w a_text-of-a-test==\n',
    ]);
  });

  test('a program that does not keep the text is a refusal', () async {
    programs.answers.add(ended(36, error: _text));

    await expectLater(store.write(_text), throwsA(isVaultRefusal(code: 36)));
  });

  for (final (name, text) in [
    ('nothing', ''),
    ('a space', 'one two'),
    ('a quote', 'one"two'),
    ('another line', 'one\ndelete-keychain'),
    ('a line at the end', 'one\n'),
  ]) {
    test('a text with $name, which the program would take as something else, '
        'never gets there', () async {
      final error = await store
          .write(text)
          .then<Object?>((_) => null, onError: (Object error) => error);

      expect(error, isArgumentError);
      expect(text.isNotEmpty && '$error'.contains(text), isFalse);
      expect(programs.commands, isEmpty);
    });
  }

  test('reads the text without the line that the program ends', () async {
    programs.answers.add(ended(0, output: '$_text\n'));

    expect(await store.read(), _text);
    expect(programs.commands, [
      ['security', 'find-generic-password', '-a', _name, '-s', _name, '-w'],
    ]);
    expect(programs.inputs, [null]);
  });

  test('takes only the end of the line away from the text', () async {
    programs.answers
      ..add(ended(0, output: '$_text \n\n'))
      ..add(ended(0, output: _text));

    expect(await store.read(), '$_text \n');
    expect(await store.read(), _text);
  });

  test('deletes what is under its name', () async {
    await store.delete();

    expect(programs.commands, [
      ['security', 'delete-generic-password', '-a', _name, '-s', _name],
    ]);
    expect(programs.inputs, [null]);
  });

  test('the code 44 is no text there, and not a failure', () async {
    programs.answers.addAll([
      ended(44, error: 'none'),
      ended(44, error: 'none'),
    ]);

    expect(await store.read(), isNull);
    await expectLater(store.delete(), completes);
  });

  for (final code in [1, 36, 45, 128]) {
    test('the code $code is a refusal to read and to delete', () async {
      programs.answers.addAll([ended(code), ended(code)]);

      await expectLater(store.read(), throwsA(isVaultRefusal(code: code)));
      await expectLater(store.delete(), throwsA(isVaultRefusal(code: code)));
    });
  }
}
