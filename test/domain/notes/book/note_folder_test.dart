import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';

void main() {
  final born = DateTime.utc(2026, 12, 24, 10);

  NoteFolder folder({String id = 'f1', String name = 'casa', DateTime? at}) {
    return NoteFolder(id: id, name: name, createdAt: at ?? born);
  }

  test('two folders with the same things are equal', () {
    expect(folder(), folder());
    expect(folder().hashCode, folder().hashCode);
  });

  test('any one thing apart makes another folder', () {
    for (final other in [
      folder(id: 'f2'),
      folder(name: 'Casa'),
      folder(at: DateTime.utc(2026, 12, 25)),
    ]) {
      expect(folder(), isNot(other));
    }
  });
}
