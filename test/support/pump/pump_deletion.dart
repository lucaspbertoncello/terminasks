import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';

import '../input/press_character.dart';
import 'pump_cursor.dart';

/// Shows the app of `pumpCursor`, goes to the card [selected] and asks to
/// delete its task.
Future<ProviderContainer> askToDelete(
  WidgetTester tester,
  String selected,
) async {
  final container = await pumpCursor(tester);
  container.read(cardFocusProvider(selected)).requestFocus();
  await tester.pump();
  await pressCharacter(tester, 'd');
  await tester.pump();
  return container;
}
