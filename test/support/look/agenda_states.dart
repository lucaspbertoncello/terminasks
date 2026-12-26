/// Every state of `agenda_look.json` without the mouse over something, and
/// where the block in the hand would be left in it.
const Map<String, String?> stillAgendaStates = {
  'agenda': null,
  'agendaNotebook': null,
  'agendaSmallest': null,
  'agendaHours': null,
  'agendaNextWeek': null,
  'agendaPastWeek': null,
  'agendaCrowded': null,
  'agendaEmpty': null,
  'agendaSized': null,
  'agendaSelected': null,
  'agendaMoving': '2026-12-25 14:00-15:00',
  'agendaStretching': '2026-12-24 13:00-15:00',
  'agendaSizingDays': null,
};

/// Where the mouse was in each state that was measured under it, one place at a
/// time, and the parts that were measured then.
final Map<String, Map<String, List<String>>> hoveredAgendaStates = {
  'agendaHover': {
    'header:2026-12-25': [
      'header:2026-12-25',
      'header:2026-12-25/weekday',
      'header:2026-12-25/number',
    ],
    'block:dinner/title': ['block:dinner', 'block:dinner/grip'],
    'block:dinner/box': ['block:dinner/box'],
    'block:run': ['block:run'],
    'block:dentist': ['block:dentist'],
    'block:books': ['block:books'],
    'block:plants@2026-12-22': ['block:plants@2026-12-22'],
    'chip:donate/title': ['chip:donate'],
    'chip:donate/box': ['chip:donate/box'],
    'chip:reading@2026-12-23': ['chip:reading@2026-12-23'],
    'hours': [
      'hours',
      for (var hour = 1; hour <= 11; hour++) 'hours/hour:$hour',
    ],
  },
  'agendaSizedHover': {
    'restore': ['restore', 'restore/key'],
  },
};
