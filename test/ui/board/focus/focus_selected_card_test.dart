import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/focus/focus_selected_card.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';

import '../../../support/pump/pump_themed.dart';
import '../../../support/tasks/sample_task.dart';

/// Shows the card of `t1`, with [selected] as the selected one, asks for the
/// focus, and gives whether the card got it.
Future<bool> _isFocused(WidgetTester tester, {required Task? selected}) async {
  late final WidgetRef screen;
  await pumpThemed(
    tester,
    ProviderScope(
      overrides: [selectedCardProvider.overrideWithValue(selected)],
      child: Consumer(
        builder: (_, ref, _) {
          screen = ref;
          return Focus(
            focusNode: ref.watch(cardFocusProvider('t1')),
            child: const SizedBox.square(dimension: 50),
          );
        },
      ),
    ),
  );

  focusSelectedCard(screen);
  await tester.pump();

  return screen.read(cardFocusProvider('t1')).hasPrimaryFocus;
}

void main() {
  testWidgets('the card of the selected task gets the focus', (tester) async {
    expect(await _isFocused(tester, selected: sampleTask()), isTrue);
  });

  testWidgets('with no task selected on the screen, nobody gets it', (
    tester,
  ) async {
    expect(await _isFocused(tester, selected: null), isFalse);
  });

  testWidgets('nor when the card of the selected one is not there', (
    tester,
  ) async {
    expect(await _isFocused(tester, selected: sampleTask(id: 't2')), isFalse);
  });
}
