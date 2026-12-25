import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/shared/new_id/new_id.dart';

/// What gives the id of a new row. A test overrides it to choose the ids.
final Provider<String Function()> newIdProvider = Provider((ref) => newId);
