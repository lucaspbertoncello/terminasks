import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';

import '../motion/moving_card.dart';
import '../pump/pump_cards.dart';
import '../pump/pump_columns.dart';
import '../pump/pump_day.dart';
import 'mouse_in_hand.dart';

/// How long the others take to make room for the card that is dragged.
const Duration dragRoom = Duration(milliseconds: 240);

/// How long a card that was let go takes to fall to its place.
const Duration fallTime = Duration(milliseconds: 280);

/// The first instant in which the fall is over.
final Duration wholeFall = fallTime + const Duration(milliseconds: 1);

/// The copy of the card that is dragged.
final Finder draggedCopy = find.byKey(const ValueKey('dragged'));

/// The dashed frame that the dragged card leaves in its place.
final Finder placeholder = find.byKey(const ValueKey('placeholder'));

/// Whether a card is being dragged, or is falling.
bool isDragging(ProviderContainer container) {
  return container.read(cardDragProvider) != null;
}

/// The ids of the cards in the column of [status], from the top. The frame of
/// the dragged one counts as its card.
List<String> cardsIn(WidgetTester tester, TaskStatus status) {
  final cards = find.descendant(
    of: columnOf(status),
    matching: find.byType(TaskCardView),
  );
  return [
    for (final card in tester.widgetList<TaskCardView>(cards)) card.task.id,
  ];
}

/// The mouse of a test with a card in it.
final class CardInHand extends MouseInHand {
  CardInHand._(super.tester, super._mouse, this._grab);

  /// Presses the card of the task [id] on its title and takes it from its
  /// place, 6 px to the right. It goes 1 px up: any lower, it would already go
  /// after a next card as tall as it is.
  static Future<CardInHand> take(WidgetTester tester, String id) async {
    final press = tester.getCenter(cardPart(id, 'title'));
    final mouse = await MouseInHand.press(tester, press);
    final hand = CardInHand._(tester, mouse, press - slotOf(tester, id).center);
    await mouse.moveTo(press + const Offset(6, -1));
    await tester.pump();
    return hand;
  }

  // From the middle of the card to the mouse.
  final Offset _grab;

  /// Takes the middle of the card to [place], and shows the first instant of
  /// what that moves.
  Future<void> bringTo(Offset place) => bringMouseTo(place + _grab);

  /// Takes the card to the column of [status], with its middle [above] the one
  /// of the card of the task [id].
  Future<void> bringOver(TaskStatus status, String id, {double above = 0}) {
    final column = tester.getCenter(columnOf(status)).dx;
    return bringTo(Offset(column, slotOf(tester, id).center.dy - above));
  }

  /// Lets the card go, and lets the database answer. The copy is then in the
  /// first instant of its fall.
  Future<void> drop() async {
    await release();
    await waitForDatabase(tester);
  }
}

/// Lets a card that was let go fall to its place, and everything end its
/// movement.
Future<void> settleDrop(WidgetTester tester) async {
  await tester.pump(wholeFall);
  await waitForDatabase(tester);
  await tester.pump(const Duration(seconds: 1));
  await waitForDatabase(tester);
}
