import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../platform/on_windows.dart';
import '../pump/pump_board.dart';
import '../pump/pump_layers.dart';
import 'recorded_sounds.dart';
import 'sound_moments.dart';

/// Something that is done in the app.
typedef MomentAct = Future<void> Function(WidgetTester tester);

/// One moment: [open] shows the app, [before] gets there, and only what [act]
/// asks for counts.
final class MomentStep {
  /// Creates the moment of [act].
  const MomentStep(this.act, {this.before, this.open = openToday});

  /// What is heard.
  final MomentAct act;

  /// What leads to it, if anything does.
  final MomentAct? before;

  /// Shows the app, whose sounds go to the player that it is given.
  final Future<void> Function(WidgetTester tester, RecordedSounds sounds) open;
}

/// What to do in the app for each moment, by its name.
typedef MomentSteps = Map<String, MomentStep>;

/// Shows the whole app as today's app was when the moments were measured, with
/// the sound on.
Future<void> openToday(WidgetTester tester, RecordedSounds sounds) {
  return pumpBoard(tester, 'board', playSound: sounds.play);
}

/// Lets what was asked for end: the database, the movements and the flights. A
/// lit fuse never stops, so this is a fixed time.
Future<void> waitUntilStill(WidgetTester tester) async {
  await settleLayer(tester);
  // The cards of another day begin to come in only after the ones before left.
  await settleLayer(tester);
}

/// One test for each moment of [steps], which compares what the app asks for
/// with what today's app plays in the same moment of [group].
void testMoments(String group, MomentSteps steps) {
  final today = soundMoments(group);
  for (final MapEntry(key: name, value: step) in steps.entries) {
    testWidgets("$group: $name sounds as in today's app", (tester) async {
      expect(today.keys, contains(name));
      final sounds = RecordedSounds();
      await step.open(tester, sounds);

      expect(await soundsOf(step, tester, sounds), today[name]);
    }, variant: onWindows);
  }
}

/// One test for all the moments of [steps], in the app of [openToday]: each one
/// begins where the one before it ended.
///
/// It is for those that do not get in each other's way, because opening the app
/// is what takes long. What differs is told by the name of the moment.
void testMomentsInARow(String group, MomentSteps steps) {
  final today = soundMoments(group);
  testWidgets("$group: ${steps.keys.join(', ')} sound as in today's app", (
    tester,
  ) async {
    expect(today.keys, containsAll(steps.keys));
    final sounds = RecordedSounds();
    await openToday(tester, sounds);

    final heard = {
      for (final MapEntry(key: name, value: step) in steps.entries)
        name: await soundsOf(step, tester, sounds),
    };

    expect(heard, {for (final name in steps.keys) name: today[name]});
  }, variant: onWindows);
}

/// What [act] asks for in the app that is on the screen and whose sounds go to
/// [sounds], once [before] is over.
Future<List<AppSound>> heardOn(
  WidgetTester tester,
  RecordedSounds sounds,
  MomentAct act, {
  MomentAct? before,
}) {
  return soundsOf(MomentStep(act, before: before), tester, sounds);
}

/// What [step] asks for in the app that is on the screen, once what leads to it
/// is over.
Future<List<AppSound>> soundsOf(
  MomentStep step,
  WidgetTester tester,
  RecordedSounds sounds,
) async {
  await step.before?.call(tester);
  await waitUntilStill(tester);
  sounds.clear();

  await step.act(tester);
  await waitUntilStill(tester);

  return sounds.asked;
}
