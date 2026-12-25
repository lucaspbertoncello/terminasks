import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<void> insertUpdatedAt(String updatedAt) {
    return database.customStatement(
      'INSERT INTO settings (key, value, updated_at) VALUES (?, ?, ?)',
      ['mode', 'dark', updatedAt],
    );
  }

  test('accepts an instant in UTC', () async {
    await insertUpdatedAt('2026-12-24T17:36:00.000Z');

    final rows = await database.customSelect('SELECT * FROM settings').get();
    expect(rows.single.data, {
      'key': 'mode',
      'value': 'dark',
      'updated_at': '2026-12-24T17:36:00.000Z',
    });
  });

  test('refuses an instant without the Z', () async {
    await expectLater(
      insertUpdatedAt('2026-12-24T17:36:00.000'),
      throwsA(
        isA<SqliteException>().having(
          (error) => error.message,
          'message',
          contains('CHECK constraint failed: updated_at GLOB'),
        ),
      ),
    );
  });
}
