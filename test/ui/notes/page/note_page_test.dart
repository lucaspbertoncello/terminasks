import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fakes/fake_note_page_actions.dart';
import '../../../support/input/click_on.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_note_page.dart';

void main() {
  testWidgets('excluir asks first', (tester) async {
    final actions = FakeNotePageActions();
    await pumpNotePage(tester, notePageOf(actions: actions));
    expect(find.text('excluir?'), findsNothing);

    await clickOn(tester, noteDelete);

    expect(actions.calls, ['ask true']);
  }, variant: onWindows);

  testWidgets('the question takes the place of the button, and each answer is '
      'heard by itself', (tester) async {
    final actions = FakeNotePageActions();
    await pumpNotePage(tester, notePageOf(actions: actions, isAsking: true));
    expect(noteDelete, findsNothing);
    expect(find.text('excluir?'), findsOneWidget);

    await clickOn(tester, find.text('excluir'));
    await clickOn(tester, find.text('manter'));

    expect(actions.calls, ['delete', 'ask false']);
  }, variant: onWindows);

  testWidgets('the text fills what is left between the title and the foot', (
    tester,
  ) async {
    await pumpNotePage(
      tester,
      notePageOf(text: const SizedBox.expand(key: ValueKey('given'))),
    );

    final text = tester.getRect(find.byKey(const ValueKey('given')));
    final foot = tester.getRect(find.byKey(const ValueKey('foot')));
    expect(text, Rect.fromLTRB(0, 53, 479, foot.top));
    expect(foot, const Rect.fromLTRB(0, 529, 479, 600));
  });

  testWidgets('the foot tells the five marks', (tester) async {
    await pumpNotePage(tester, notePageOf());

    final foot = find.byKey(const ValueKey('foot'));
    expect(
      [
        for (final text in tester.widgetList<Text>(
          find.descendant(of: foot, matching: find.byType(Text)),
        ))
          text.data,
      ],
      [
        ...[r'$', 'tópico'],
        ...['-', 'item'],
        ...['[ ]', 'caixa'],
        ...['#', 'comentário'],
        ...['[palavra](link)', 'link, ou cole o link sobre a palavra'],
      ],
    );
  });
}
