import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/delete_folder_question.dart';

void main() {
  for (final (count, question) in const [
    (0, 'excluir a pasta?'),
    (1, 'excluir a pasta? a nota vai para a raiz.'),
    (2, 'excluir a pasta? as 2 notas vão para a raiz.'),
  ]) {
    test('with $count notes: $question', () {
      expect(deleteFolderQuestion(count), question);
    });
  }
}
