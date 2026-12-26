import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../../pump/pump_board.dart';
import '../../pump/pump_command_line.dart';
import '../moment_acts.dart';
import '../recorded_sounds.dart';
import '../test_moments.dart';

/// The moments of the group `command` in an order in which each one begins where
/// the one before it ended: the sound on, the day it is and the board on screen.
final MomentSteps commandStepsInARow = {
  'commandOpen': MomentStep(press(':')),
  'commandEsc': MomentStep(pressKey(LogicalKeyboardKey.escape)),
  'commandTab': MomentStep(
    pressKey(LogicalKeyboardKey.tab),
    before: (tester) => writeCommand(tester, 'ca'),
  ),
  'commandEmpty': MomentStep(
    _run(''),
    before: pressKey(LogicalKeyboardKey.escape),
  ),
  for (final (name, text) in [
    ('commandUnknown', 'zz'),
    ('commandNewEmpty', 'nova'),
    ('commandNewWrong', 'nova Ligar para o contador +zz'),
    ('commandToday', 'hoje'),
    ('commandDayWrong', 'dia 31/02'),
    ('commandScheme', 'tema'),
    ('commandSchemeName', 'tema argila'),
    ('commandSchemeWrong', 'tema azul'),
    ('commandSoundOnAgain', 'som ligado'),
    ('commandViewSame', 'ver quadro'),
    ('commandViewWrong', 'ver azul'),
    ('commandFontWrong', 'fonte azul'),
    ('commandToneSame', 'modo escuro'),
    ('commandToneWrong', 'modo azul'),
    ('commandNew', 'nova Ligar para o contador'),
    ('commandTone', 'modo'),
  ])
    name: MomentStep(_run(text)),
};

/// The other moments of the group `command`, each one in an app of its own.
final MomentSteps commandSteps = {
  'commandNewExtreme': MomentStep(_run('nova Ligar para o contador !extreme')),
  'commandTodayAway': MomentStep(_run('hoje'), before: _goToSaturday),
  'commandDay': MomentStep(_run('dia amanhã')),
  'commandSoundOff': MomentStep(_run('som')),
  'commandSoundOn': MomentStep(_run('som'), open: _openSilent),
  'commandCategories': MomentStep(_run('categorias')),
  'commandNotes': MomentStep(_run('notas')),
  'commandFixed': MomentStep(_run('fixas')),
  'commandView': MomentStep(_run('ver agenda')),
  'commandFont': MomentStep(_run('fonte')),
  'commandHelp': MomentStep(_run('ajuda')),
};

/// Types [text] in the command line, from its key to Enter.
MomentAct _run(String text) =>
    (tester) => runCommand(tester, text);

Future<void> _goToSaturday(WidgetTester tester) async {
  tester.container().read(openDayProvider.notifier).open(Day(2026, 12, 26));
}

/// The app of `openToday`, with the sound off.
Future<void> _openSilent(WidgetTester tester, RecordedSounds sounds) {
  return pumpBoard(tester, 'board', playSound: sounds.play, isSoundOn: false);
}
