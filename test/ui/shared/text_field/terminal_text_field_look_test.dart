import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/look/pump_and_compare.dart';
import '../../../support/look/today_look.dart';
import '../../../support/platform/on_windows.dart';

final TerminalTypography _typography = TerminalTypography(font: AppFont.geist);

void main() {
  for (final (state, path, name, style) in [
    ('board', 'search/field', 'with its hint', _typography.smallField),
    ('noMatch', 'search/field', 'with a text', _typography.smallField),
    ('formNew', 'form/titleField', 'with its hint', _typography.body),
    ('formEdit', 'form/titleField', 'with a text', _typography.body),
  ]) {
    for (final tone in Tone.values) {
      testWidgets('$path $name has the letters of today, in ${tone.code}', (
        tester,
      ) async {
        final look = TodayLook.read(state);
        final part = look.parts[path]!;
        final isHint = name == 'with its hint';
        final text = TextEditingController(text: isHint ? '' : part.text);
        final focus = FocusNode();
        addTearDown(text.dispose);
        addTearDown(focus.dispose);
        final [owner, own] = path.split('/');
        final colors = clayPalette(tone);

        final differences = await pumpAndCompare(
          tester,
          look,
          // The box is not of the field: the test draws today's around it.
          SizedBox.fromSize(
            key: ValueKey(owner),
            size: part.rect.size,
            child: Container(
              key: ValueKey(own),
              alignment: Alignment.center,
              // A browser has the letters of the input of a line of the form
              // one pixel below the middle: two above move the middle by one.
              padding: owner == 'form' ? const EdgeInsets.only(top: 2) : null,
              decoration: part.probes.isEmpty
                  ? null
                  : BoxDecoration(
                      color: colors.bg,
                      border: Border.all(color: colors.accent),
                      borderRadius: BorderRadius.circular(4),
                    ),
              child: TerminalTextField(
                controller: text,
                focusNode: focus,
                semanticLabel: 'campo',
                style: style,
                hint: isHint ? part.text : null,
              ),
            ),
          ),
          at: path,
          covers: {path},
          tone: tone,
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }
}
