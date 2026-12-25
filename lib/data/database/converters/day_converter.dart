import 'package:drift/drift.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// Saves a [Day] as `YYYY-MM-DD`.
class DayConverter extends TypeConverter<Day, String> {
  /// Creates the converter.
  const DayConverter();

  @override
  Day fromSql(String fromDb) {
    return Day.tryParse(fromDb) ??
        (throw FormatException('Not a saved day', fromDb));
  }

  @override
  String toSql(Day value) => value.code;
}
