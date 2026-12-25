import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scrollbar.dart';

import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';
import '../../../../support/pump/routine_forms.dart';

void main() {
  testWidgets('a fixed task with a title of 90 letters and chosen days fits '
      'the smallest window, and the middle scrolls', (tester) async {
    final form = routineForm('plants').copyWith(
      title: 'abcdefghi ' * 9,
      repetition: Repetition.none.choosing(RepetitionKind.chosen, weekday: 4),
    );

    await pumpTaskForm(tester, form: form, physicalSize: const Size(980, 640));

    final box = tester.getRect(formPart('form'));
    expect(box.height, 563);
    for (final name in ['title', 'close', 'delete', 'onlyThisDay', 'submit']) {
      expect(
        box.contains(tester.getRect(formPart(name)).center),
        isTrue,
        reason: name,
      );
    }
    final title = tester.getRect(formPart('titleField'));
    expect(title.left >= box.left && title.right <= box.right, isTrue);
    final bar = find
        .byType(TerminalScrollbar)
        .evaluate()
        .map((bar) => tester.getRect(find.byWidget(bar.widget)))
        .singleWhere((bar) => !bar.isEmpty);
    expect(tester.getRect(formPart('categoryField')).bottom > bar.bottom, true);
    expect(tester.takeException(), isNull);
  }, variant: onWindows);
}
