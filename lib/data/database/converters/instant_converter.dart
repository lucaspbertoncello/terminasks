import 'package:drift/drift.dart';

/// Saves an instant in UTC, as `YYYY-MM-DDTHH:MM:SS.mmmZ`.
///
/// The text always has the same length, so sorting it sorts the instants. What
/// is read back is in UTC.
class InstantConverter extends TypeConverter<DateTime, String> {
  /// Creates the converter.
  const InstantConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb);

  @override
  String toSql(DateTime value) {
    // With microseconds, toIso8601String would write six decimal places.
    return DateTime.fromMillisecondsSinceEpoch(
      value.millisecondsSinceEpoch,
      isUtc: true,
    ).toIso8601String();
  }
}
