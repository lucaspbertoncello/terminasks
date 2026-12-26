/// The blocks of agendaHours that start and end together, each with the one
/// that has its place today: today puts first the one that the list has first,
/// and the app, the one of the first id. It comes from pieces 9 and 11.
const Map<String, String> swappedAgendaBlocks = {
  'block:dinner': 'block:class@2026-12-24',
  'block:class@2026-12-24': 'block:dinner',
};

/// The state in which they are.
const String swappedAgendaState = 'agendaHours';

/// Whether this app draws [path], of a block or not, as today's app does in
/// [state].
bool isAgendaPartOfToday(String path, String state) {
  return state != swappedAgendaState ||
      !swappedAgendaBlocks.containsKey(path.split('/').first);
}
