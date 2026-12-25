import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/column_count_label.dart';

void main() {
  for (final (count, label) in [
    (0, '0 tarefas'),
    (1, '1 tarefa'),
    (12, '12 tarefas'),
  ]) {
    test('a column with $count is read as $label', () {
      expect(columnCountLabel(count), label);
    });
  }
}
