import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/database/app_database.dart';

/// The open database. The startup overrides it with the one it opened.
final Provider<AppDatabase> appDatabaseProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives the database.'),
);
