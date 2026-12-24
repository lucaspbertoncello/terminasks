import 'dart:convert';
import 'dart:io';

import 'package:terminasks/domain/calendar/day.dart';

/// The answers of today's app recorded in the file [name] of `test/oracle/`.
Object? readOracleFile(String name) {
  return jsonDecode(File('test/oracle/$name').readAsStringSync());
}

/// The entries of [list], a list of objects of an oracle file.
List<Map<String, Object?>> oracleEntries(Object? list) {
  return (list as List<Object?>).cast<Map<String, Object?>>();
}

/// The day written as [code] in an oracle file.
///
/// Throws a [FormatException] when the text is not a day.
Day oracleDay(Object? code) {
  final day = Day.tryParse(code as String);
  if (day == null) {
    throw FormatException('This is not a day', code);
  }
  return day;
}
