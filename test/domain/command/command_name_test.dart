import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/command/command_name.dart';

import '../../support/oracle/oracle_commands.dart';

void main() {
  final today = oracleCommands();

  test('there are the 13 commands that were measured, in their order', () {
    expect(today, hasLength(13));
    expect(
      [for (final name in CommandName.values) name.code],
      [for (final command in today) command.code],
    );
  });

  for (final (index, command) in today.indexed) {
    test('${command.code} has the usage and the note of today', () {
      final name = CommandName.values[index];

      expect(
        (usage: name.usage, note: name.note),
        (usage: command.usage, note: command.note),
      );
    });
  }

  test('a name that is whole or cut short finds its command', () {
    expect(commandNamed('notas'), CommandName.notes);
    expect(commandNamed('NÓ'), CommandName.add);
    expect(commandNamed('not'), CommandName.notes);
  });

  test('one letter alone names no command', () {
    expect(commandNamed('h'), isNull);
    expect(commandNamed('n'), isNull);
  });

  test('a word that starts no name finds no command', () {
    expect(commandNamed('novas'), isNull);
    expect(commandsStartingWith('zz'), isEmpty);
  });

  test('the commands that start with a word come in their order', () {
    expect(commandsStartingWith('F'), [CommandName.routines, CommandName.font]);
  });

  test('`copia` is a whole name, and with `c` alone the categories win', () {
    expect(commandNamed('cópia'), CommandName.backup);
    expect(commandNamed('co'), CommandName.backup);
    expect(commandNamed('copias'), isNull);
    expect(commandsStartingWith('c'), [
      CommandName.categories,
      CommandName.backup,
    ]);
  });

  test('every command starts with nothing', () {
    expect(commandsStartingWith(''), CommandName.values);
  });
}
