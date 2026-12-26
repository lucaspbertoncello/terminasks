import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  testWidgets('who uses it can follow how far the text is scrolled', (
    tester,
  ) async {
    final text = TextEditingController(text: 'linha\n' * 10);
    final focus = FocusNode();
    final scroll = ScrollController();
    addTearDown(text.dispose);
    addTearDown(focus.dispose);
    addTearDown(scroll.dispose);

    await pumpThemed(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          height: 72,
          child: TerminalTextField(
            controller: text,
            focusNode: focus,
            scrollController: scroll,
            semanticLabel: 'descrição',
            style: TerminalTypography(font: AppFont.geist).body,
            isMultiline: true,
          ),
        ),
      ),
    );
    await tester.pump();

    // Eleven lines of 24, and three of them are seen.
    expect(scroll.position.maxScrollExtent, 192);
  }, variant: onWindows);
}
