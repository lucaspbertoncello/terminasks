import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/shared/field_box/field_box.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

bool _hasRing(WidgetTester tester, String name) {
  return tester
      .widget<FieldBox>(
        find.descendant(
          of: formPart(name),
          matching: find.byType(FieldBox),
          matchRoot: true,
        ),
      )
      .isFocused;
}

void main() {
  testWidgets('a day that is not today does not say today', (tester) async {
    await pumpTaskForm(
      tester,
      form: TaskFormState.blank(day: Day(2027, 1, 4), category: null),
    );

    expect(find.text('seg'), findsOneWidget);
    expect(find.text('04/01/2027'), findsOneWidget);
    expect(find.text('hoje'), findsNothing);
  }, variant: onWindows);

  testWidgets('with no category the field says nenhuma, in grey', (
    tester,
  ) async {
    await pumpTaskForm(
      tester,
      form: TaskFormState.blank(day: formToday, category: null),
    );

    // The line of the note says it too.
    final none = find.descendant(
      of: formPart('categoryField'),
      matching: find.text('nenhuma'),
    );
    expect(tester.widget<Text>(none).style?.color, clayPalette(Tone.dark).fg3);
    final swatch = tester.widget<Container>(
      find.descendant(of: formPart('swatch'), matching: find.byType(Container)),
    );
    final border = (swatch.decoration as BoxDecoration).border as Border;
    expect(border.top.color, clayPalette(Tone.dark).line2);
    // An inset shadow of today's app, which a browser does not cut to 1 px.
    expect(border.top.width, 1.5);
    expect(tester.getSize(formPart('swatch')), const Size(10, 10));
  }, variant: onWindows);

  for (final field in ['dayField', 'categoryField']) {
    testWidgets('the ▾ of $field is the one of its letters, of 15 px', (
      tester,
    ) async {
      await pumpTaskForm(tester);
      final arrow = find.descendant(
        of: formPart(field),
        matching: find.byType(TerminalGlyph),
      );

      expect(
        tester.widget<TerminalGlyph>(arrow).shape,
        TerminalGlyphShape.expandBody,
      );
      // Inside the border and the side of 10, in the middle of the 38 px.
      final box = tester.getRect(formPart(field));
      final at = tester.getRect(arrow);
      expect(box.right - at.right, 11);
      expect(at.top - box.top, 7);
    }, variant: onWindows);
  }

  for (final (field, open) in [
    ('dayField', 'calendar'),
    ('categoryField', 'picker'),
  ]) {
    testWidgets('a second click on $field closes what the first one opened', (
      tester,
    ) async {
      await pumpTaskForm(tester, form: essayForm());

      await clickOnForm(tester, field);
      expect(formPart(open), findsOneWidget);
      await clickOnForm(tester, field);

      expect(formPart(open), findsNothing);
    }, variant: onWindows);
  }

  testWidgets('a click has no ring, and the keyboard brings it', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());

    await tester.tap(formPart('dayField'), kind: PointerDeviceKind.mouse);
    await tester.tap(formPart('categoryField'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(_hasRing(tester, 'dayField'), isFalse);
    expect(_hasRing(tester, 'categoryField'), isFalse);
    // It only opens the lists: nothing of the task changes.
    expect(shown.log, isEmpty);

    shown.titleFocus.requestFocus();
    await tester.pump();
    // Past the description and the note.
    for (var press = 0; press < 3; press++) {
      await pressTab(tester);
    }
    await tester.pumpAndSettle();

    expect(_hasRing(tester, 'dayField'), isTrue);
  }, variant: onWindows);
}
