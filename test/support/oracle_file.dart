import 'dart:convert';
import 'dart:io';

/// The answers of today's app recorded in the file [name] of `test/oracle/`.
Object? readOracleFile(String name) {
  return jsonDecode(File('test/oracle/$name').readAsStringSync());
}
