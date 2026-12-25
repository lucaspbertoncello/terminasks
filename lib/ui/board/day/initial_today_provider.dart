import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// The day it was when the app opened. The startup overrides it with the one
/// it took the late tasks to.
final Provider<Day> initialTodayProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives today.'),
);
