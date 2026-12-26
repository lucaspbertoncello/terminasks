import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/command/command_name.dart';
import 'package:terminasks/ui/help/help_lines.dart';

import '../../support/look/today_look.dart';

void main() {
  test('the 39 lines are those that were measured, in their order', () {
    final parts = TodayLook.read('help').parts;
    final today = [
      for (var line = 0; parts.containsKey('help/line:$line'); line++)
        (
          keys: [
            for (var key = 0; parts['help/line:$line/key:$key'] != null; key++)
              parts['help/line:$line/key:$key']?.text,
          ],
          text: parts['help/line:$line/text']?.text,
        ),
    ];

    expect(today, hasLength(39));
    expect(
      [for (final line in helpLines) '${line.keys} ${line.text}'],
      [for (final line in today) '${line.keys} ${line.text}'],
    );
  });

  test('every command has its own line, with `:` in one key', () {
    for (final command in CommandName.values) {
      expect(
        helpLines.where((line) => line.keys.contains(':${command.code}')),
        [isA<HelpLine>().having((line) => line.keys, 'keys', hasLength(1))],
        reason: command.code,
      );
    }
  });
}
