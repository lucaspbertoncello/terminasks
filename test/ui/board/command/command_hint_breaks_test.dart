import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/command/command_hints.dart';
import 'package:terminasks/domain/command/command_name.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/command/command_hints_box.dart';
import 'package:terminasks/ui/shared/title/render_title.dart';

import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/oracle/oracle_file.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_command_line.dart';
import '../../../support/pump/pump_themed.dart';

/// The lines of the name and of what it does, in one suggestion.
typedef _Lines = ({List<String> name, List<String> note});

/// The suggestions of `command_breaks.json` in [font]: those in which the name
/// or what it does take more than one line, by the whole of the name.
Map<String, _Lines> _measured(AppFont font) {
  final file = readOracleFile('command_breaks.json') as Map<String, Object?>;
  List<String> linesOf(Object? lines) => (lines! as List<Object?>).cast();
  return {
    for (final entry in oracleEntries(file['hints']))
      if (entry['font'] == font.code)
        linesOf(entry['name']).join(' '): (
          name: linesOf(entry['name']),
          note: linesOf(entry['note']),
        ),
  };
}

/// The lines in which the [part] of the suggestion [row] is on the screen.
List<String> _shown(WidgetTester tester, int row, String part) {
  final drawn = tester.renderObject<RenderTitle>(
    find.descendant(
      of: find.byKey(ValueKey('row:$row')),
      matching: find.byKey(ValueKey(part)),
    ),
  );
  return drawn.lines;
}

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    testWidgets('each suggestion breaks its lines as today in ${font.code}', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: CommandHintsBox(
            hints: commandHints('', tone: Tone.dark, font: font),
          ),
        ),
        font: font,
      );
      expect(hintsBox, findsOne);
      final measured = _measured(font);

      final shown = {
        for (final (row, command) in CommandName.values.indexed)
          command.usage: (
            name: _shown(tester, row, 'name'),
            note: _shown(tester, row, 'note'),
          ).toString(),
      };

      expect(shown, {
        for (final command in CommandName.values)
          command.usage:
              (measured[command.usage] ??
                      (name: [command.usage], note: [command.note]))
                  .toString(),
      });
      // Nothing that was measured is left out.
      expect(
        CommandName.values.map((command) => command.usage),
        containsAll(measured.keys),
      );
    }, variant: onWindows);
  }
}
