import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import 'pump_themed.dart';

/// The text of the field, and the focus of the field and of the button.
typedef FieldOverButton = ({
  TextEditingController text,
  FocusNode field,
  FocusNode button,
});

/// Shows a field with [text] over a button, both without the focus.
Future<FieldOverButton> pumpFieldOverButton(
  WidgetTester tester,
  String text,
) async {
  final shown = (
    text: TextEditingController(text: text),
    field: FocusNode(),
    button: FocusNode(),
  );
  addTearDown(shown.text.dispose);
  addTearDown(shown.field.dispose);
  addTearDown(shown.button.dispose);
  await pumpThemed(
    tester,
    Column(
      children: [
        TerminalTextField(
          controller: shown.text,
          focusNode: shown.field,
          semanticLabel: 'título',
          style: TerminalTypography(font: AppFont.geist).body,
        ),
        SmallButton(
          label: 'excluir',
          focusNode: shown.button,
          onPressed: () {},
        ),
      ],
    ),
  );
  return shown;
}
