import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';

import '../pump/pump_notes_list.dart';

/// The line of the folder `house`, without its notes.
final Finder houseRow = listPart('folder:house', 'row');

/// The labels of the chips on the screen.
List<String> chipLabels(WidgetTester tester) => [
  for (final chip in tester.widgetList<SmallButton>(find.byType(SmallButton)))
    chip.label,
];

/// The color of the drawing of the row keyed [owner], which has only one.
Color? iconInk(WidgetTester tester, String owner) {
  return tester
      .widget<TerminalGlyph>(
        find.descendant(
          of: listPart(owner),
          matching: find.byType(TerminalGlyph),
        ),
      )
      .color;
}

/// The color of the letters of the row named [name].
Color? nameInk(WidgetTester tester, String name) {
  return tester.widget<Text>(find.text(name)).style?.color;
}
