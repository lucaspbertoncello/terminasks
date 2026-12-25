import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../../support/look/look_differences.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/pixels/ground_of.dart';
import '../../../../support/pixels/style_of.dart';
import '../../../../support/pump/pump_task_form.dart';

const String _plus = 'picker/create/plus';

bool _isOfCalendar(String path) => path.startsWith('calendar');

// The foot of a `+` is not on a row that is clear in every engine: it has a
// test of its own.
bool _isOfList(String path) => path.startsWith('picker') && path != _plus;

Future<void> _typeNew(WidgetTester tester) async {
  await tester.enterText(formEditable('find'), 'Sa');
  await tester.pumpAndSettle();
}

void main() {
  for (final tone in Tone.values) {
    for (final (state, form, field, isCovered) in [
      ('pickDay', newForm, 'dayField', _isOfCalendar),
      ('pickStart', essayForm, 'startField', _isOfList),
      ('pickEnd', essayForm, 'endField', _isOfList),
      ('pickCategory', essayForm, 'categoryField', _isOfList),
      ('pickCategoryNew', essayForm, 'categoryField', _isOfList),
    ]) {
      testWidgets('$state is the one of today, in ${tone.code}', (
        tester,
      ) async {
        await pumpTaskForm(tester, form: form(), tone: tone);
        await clickOnForm(tester, field);
        if (state == 'pickCategoryNew') {
          await _typeNew(tester);
        }

        expect(
          await lookDifferences(
            tester,
            TodayLook.read(state),
            tone: tone,
            covers: isCovered,
          ),
          isEmpty,
        );
      });
    }

    testWidgets('the + of the new category is the one of today, in '
        '${tone.code}', (tester) async {
      final today = TodayLook.read('pickCategoryNew').parts[_plus]!;
      await pumpTaskForm(tester, form: essayForm(), tone: tone);
      await clickOnForm(tester, 'categoryField');
      await _typeNew(tester);

      expect(
        tester.getRect(formPart('plus')),
        rectMoreOrLessEquals(today.rect, epsilon: 1),
      );
      expect(
        borderOf(tester, formPart('plus')),
        TerminalTints(clayPalette(tone), tone).createBorder,
      );
      final style = styleOf(tester, '+');
      expect(style?.color, today.inkIn(tone));
      expect(style?.fontWeight, FontWeight.w600);
      final letters = tester.renderObject<RenderParagraph>(find.text('+'));
      final baseline = letters.getDryBaseline(
        letters.constraints,
        TextBaseline.alphabetic,
      );
      expect(
        letters.localToGlobal(Offset(0, baseline ?? 0)).dy.round(),
        today.baseline,
      );
    });
  }
}
