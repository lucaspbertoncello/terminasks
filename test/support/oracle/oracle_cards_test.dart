import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/due/due_text.dart';

import 'oracle_cards.dart';

void main() {
  final cards = oracleCards();

  test('there are 66 cards and 9 moments of a fuse to compare with', () {
    expect(cards, hasLength(66));
    expect(oracleFuseSeconds(), hasLength(9));
  });

  test('a card keeps its moment, its category and what is expected', () {
    final card = cards.first;

    expect(card.now, DateTime(2026, 12, 24, 14, 36));
    expect(card.task.id, 't361');
    expect(card.category?.name, 'Casa');
    expect(card.kind, DueKind.soon);
    expect(card.mark, ' ');
    expect(card.due, [
      (text: '15:00–16:00 ', kind: DueTextKind.plain),
      (text: 'em 24 min', kind: DueTextKind.relative),
    ]);
    expect(card.label, startsWith('Regar as plantas. Casa.'));
    expect(card.fuse, isNull);
  });

  test('a category that is gone comes as none', () {
    final card = cards[5];

    expect(card.task.categoryId, 'nao-existe');
    expect(card.category, isNull);
  });

  test('a fuse keeps its fields', () {
    expect(cards[12].fuse, (
      left: 0.4,
      isLit: true,
      isOver: false,
      text: 'T−00:24:00',
    ));
    expect(oracleFuseSeconds().last, (
      now: DateTime(2026, 12, 24, 16, 1, 2),
      fuse: (left: 0.0, isLit: false, isOver: true, text: 'T+01:01:02'),
      spoken: 'Prazo estourado.',
    ));
  });
}
