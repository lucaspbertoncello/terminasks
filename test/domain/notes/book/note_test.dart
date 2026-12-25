import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note.dart';

void main() {
  final born = DateTime.utc(2026, 12, 24, 10);
  final changed = DateTime.utc(2026, 12, 25, 10);

  Note note({
    String id = 'n1',
    String title = 'contas',
    String? folderId = 'f1',
    DateTime? createdAt,
    DateTime? changedAt,
  }) {
    return Note(
      id: id,
      title: title,
      folderId: folderId,
      createdAt: createdAt ?? born,
      changedAt: changedAt ?? changed,
    );
  }

  test('two notes with the same things are equal', () {
    expect(note(), note());
    expect(note().hashCode, note().hashCode);
  });

  test('any one thing apart makes another note', () {
    for (final other in [
      note(id: 'n2'),
      note(title: 'Contas'),
      note(folderId: null),
      note(createdAt: changed),
      note(changedAt: born),
    ]) {
      expect(note(), isNot(other));
    }
  });
}
