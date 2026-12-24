import 'package:drift/drift.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';

/// Saves a [ClockTime] as `HH:MM`.
class ClockTimeConverter extends TypeConverter<ClockTime, String> {
  /// Creates the converter.
  const ClockTimeConverter();

  @override
  ClockTime fromSql(String fromDb) {
    return ClockTime.tryParse(fromDb) ??
        (throw FormatException('Not a saved time', fromDb));
  }

  @override
  String toSql(ClockTime value) => value.code;
}
