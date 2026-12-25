import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';

/// The size the agenda opens in: the standard one, unless the startup says
/// another.
final Provider<AgendaSize> initialAgendaSizeProvider = Provider(
  (ref) => AgendaSize.standard,
);
