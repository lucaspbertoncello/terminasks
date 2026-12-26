import '../../pump/pump_agenda_day.dart';
import '../moment_acts.dart';
import '../test_moments.dart';

/// The moments of the group `agenda` that change no task.
final MomentSteps agendaSteps = {
  'agendaSelect': MomentStep(press('j'), before: _openAgenda),
  'agendaPress': MomentStep(
    click(agendaBlock('budget', 'title')),
    before: _openAgenda,
  ),
  'agendaWithoutBlock': MomentStep(press('x'), before: _openAgenda),
  'agendaPlusOnBoard': MomentStep(press('+')),
};

final MomentAct _openAgenda = press('v');
