import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/board/form/fields/hour_field.dart';
import 'package:terminasks/ui/board/form/fields/title_field.dart';
import 'package:terminasks/ui/notes/list/folder_name_field.dart';

import '../../../support/fonts/field_row.dart';
import '../../../support/fonts/letters_row.dart';
import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/pump/pump_themed.dart';
import '../../../support/sound/play_nothing.dart';

final Finder _editable = find.byType(EditableText);

/// Shows [child] at the top of the screen, 300 px wide.
Future<void> _pump(WidgetTester tester, Widget child, AppFont font) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 300, child: child),
    ),
    font: font,
  );
}

FocusNode _newFocus() {
  final focus = FocusNode();
  addTearDown(focus.dispose);
  return focus;
}

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    // The line of 24 px in the middle of a box of 36.
    final inForm = (36 - 24) / 2 + fieldRow(font);

    testWidgets('the title stands where a browser has it, in ${font.name}', (
      tester,
    ) async {
      await _pump(
        tester,
        TitleField(
          title: 'Relatório',
          focusNode: _newFocus(),
          isMissing: false,
          onChanged: (_) {},
        ),
        font,
      );

      expect(lettersRow(tester, _editable, font), inForm);
    });

    testWidgets('an hour stands where a browser has it, in ${font.name}', (
      tester,
    ) async {
      await _pump(
        tester,
        HourField(
          time: ClockTime(14, 0),
          semanticLabel: 'Início',
          options: () => const [],
          isOpen: false,
          onShow: ({required isOpen}) {},
          onTime: (_) {},
          onSound: playNothing,
        ),
        font,
      );

      expect(lettersRow(tester, _editable, font), inForm);
    });

    testWidgets('the name of a folder stands where a browser has it, in '
        '${font.name}', (tester) async {
      await _pump(
        tester,
        FolderNameField(
          name: 'casa',
          focusNode: _newFocus(),
          onSave: (_) {},
          onCancel: () {},
        ),
        font,
      );

      expect(
        lettersRow(tester, _editable, font),
        (FolderNameField.height - 24) / 2 + fieldRow(font),
      );
    });
  }
}
