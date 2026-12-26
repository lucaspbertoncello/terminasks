import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  setUpAll(loadAppFonts);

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

  for (final font in AppFont.values) {
    testWidgets('in ${font.name}, the text that follows its cursor stops on a '
        'whole pixel', (tester) async {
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
            height: 74,
            child: TerminalTextField(
              controller: text,
              focusNode: focus,
              scrollController: scroll,
              semanticLabel: 'descrição',
              style: TerminalTypography(font: font).body,
              isMultiline: true,
            ),
          ),
        ),
        font: font,
      );
      focus.requestFocus();
      text.selection = const TextSelection.collapsed(offset: 0);
      await tester.pumpAndSettle();

      final seen = <double>{};
      for (final (key, times) in [
        (LogicalKeyboardKey.arrowDown, 9),
        (LogicalKeyboardKey.arrowUp, 9),
      ]) {
        for (var press = 0; press < times; press++) {
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
          seen.add(scroll.position.pixels);
        }
      }

      expect(seen.length, greaterThan(5));
      expect([
        for (final place in seen)
          if (place != place.roundToDouble()) place,
      ], isEmpty);
    }, variant: onWindows);
  }
}
