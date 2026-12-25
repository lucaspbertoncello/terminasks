import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scrollbar.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/oracle/layout_expectations.dart';
import '../../../../support/pixels/with_shadows.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

const Size _smallest = Size(980, 640);

/// The bars that have a size: the ones that are seen.
Iterable<Rect> _bars(WidgetTester tester) {
  return find
      .byType(TerminalScrollbar)
      .evaluate()
      .map((bar) => tester.getRect(find.byWidget(bar.widget)))
      .where((bar) => !bar.isEmpty);
}

void main() {
  testWidgets('in the smallest window the head and the foot stay in view and '
      'the middle scrolls', (tester) async {
    await pumpTaskForm(tester, physicalSize: _smallest);

    final box = tester.getRect(formPart('form'));
    expect(box.width, 600);
    // 88% of 640, cut to a whole pixel.
    expect(box.height, 563);
    expect(box.center.dx, 490);
    for (final name in ['title', 'close', 'cancel', 'submit']) {
      expect(box.contains(tester.getRect(formPart(name)).center), isTrue);
    }
    final bar = _bars(tester).single;
    expect(bar.width, 11);
    expect(bar.right, box.right - 1);
    expect(tester.getRect(formPart('categoryField')).bottom > bar.bottom, true);
    // The hours still share the room that is left.
    expect(tester.getRect(formPart('endField')).right, bar.left - 18);
  }, variant: onWindows);

  testWidgets('in a narrow window it leaves 16 px at each side', (
    tester,
  ) async {
    await pumpTaskForm(tester, physicalSize: const Size(600, 900));

    final box = tester.getRect(formPart('form'));
    expect((box.left, box.right), (16, 584));
  }, variant: onWindows);

  testWidgets('a long description scrolls inside its field', (tester) async {
    final form = newForm().copyWith(description: 'palavra ' * 35);
    await pumpTaskForm(tester, form: form);

    final field = tester.getRect(formPart('descriptionField'));
    expect(field.height, 88);
    final bar = _bars(tester).single;
    expect(bar.right, field.right - 1);
    expect(bar.height, 86);
    expect(tester.getRect(formEditable('descriptionField')).height, 72);
  }, variant: onWindows);

  testWidgets('a short description has no bar', (tester) async {
    await pumpTaskForm(tester, form: essayForm());

    expect(_bars(tester), isEmpty);
  }, variant: onWindows);

  testWidgets('a name of 24 letters fits in the category', (tester) async {
    await pumpTaskForm(
      tester,
      form: newForm().copyWith(
        category: () =>
            Category(id: 'long', name: 'a' * 24, color: CategoryColor.violet),
      ),
    );

    final name = tester.getRect(formPart('name'));
    final field = tester.getRect(formPart('categoryField'));
    // The rounding of a letter is of each system.
    expect(name.width, moreOrLessEquals(216, epsilon: 0.01));
    expect(name.right, lessThan(field.right - 20));
  }, variant: onWindows);

  testWidgets('a start that was never set shows hh:mm', (tester) async {
    await pumpTaskForm(tester, form: essayForm().copyWith(start: () => null));

    expect(find.text('hh:mm'), findsOneWidget);
  }, variant: onWindows);

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('every box starts and ends on whole pixels at $pixelRatio', (
      tester,
    ) async {
      await pumpTaskForm(
        tester,
        form: essayForm(),
        pixelRatio: pixelRatio,
        physicalSize: const Size(1920, 1080),
      );

      expectWholePixels([
        for (final name in [
          'form',
          'close',
          'titleField',
          'descriptionField',
          'dayField',
          'startField',
          'endField',
          'preset:0',
          'preset:4',
          'priority:3',
          'categoryField',
          'swatch',
          'delete',
          'cancel',
          'submit',
        ])
          tester.getRect(formPart(name)),
      ], pixelRatio);
    }, variant: onWindows);
  }

  testWidgets('it casts the shadow of a dialog', (tester) async {
    await withShadows(() async {
      await pumpTaskForm(tester);

      final box = tester.widget<Container>(
        find
            .descendant(
              of: formPart('form'),
              matching: find.byType(Container),
              matchRoot: true,
            )
            .first,
      );
      final decoration = box.decoration as BoxDecoration;
      expect(decoration.boxShadow, [
        browserShadow(
          color: clayPalette(Tone.dark).shadow,
          down: 30,
          blur: 60,
          spread: -20,
        ),
      ]);
      expect(decoration.borderRadius, BorderRadius.circular(8));
    });
  }, variant: onWindows);
}
