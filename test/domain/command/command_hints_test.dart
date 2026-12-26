import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/command/command_hints.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../support/oracle/oracle_commands.dart';

void main() {
  final hints = oracleHints();
  final completions = oracleCompletions();

  test('there are 59 lines and 20 completions that were measured', () {
    expect(hints, hasLength(59));
    expect(completions, hasLength(20));
  });

  for (final (index, hint) in hints.indexed) {
    test('line $index, "${hint.text}", is suggested as today', () {
      final rows = commandHints(hint.text, tone: hint.tone, font: hint.font);

      expect(rows, hint.rows);
    });
  }

  for (final (index, completion) in completions.indexed) {
    test('Tab $index, on "${completion.text}", completes as today', () {
      expect(completedCommand(completion.text), completion.result);
    });
  }

  for (final text in ['fonte g ', 'modo claro ', 'tema argila ']) {
    test('a space after the option of "$text" leaves no suggestion', () {
      expect(_suggested(text), isEmpty);
    });
  }

  test('a command with no options keeps its own line after a space', () {
    expect(_suggested('ver ').single.name, 'ver <quadro|agenda|heatmap>');
  });
}

List<CommandHint> _suggested(String text) {
  return commandHints(text, tone: Tone.dark, font: AppFont.geist);
}
