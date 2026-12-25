import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/command_sound_player.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/fakes/fake_programs.dart';

void main() {
  late FakePrograms programs;

  CommandSoundPlayer playerOf(String operatingSystem) {
    return CommandSoundPlayer(
      commands: soundCommands[operatingSystem] ?? [],
      directory: '/sounds',
      start: programs.start,
    );
  }

  List<String> askedPrograms() => [
    for (final command in programs.asked) command.first,
  ];

  /// Plays a sound whose program ends with [code].
  Future<void> playWith(
    WidgetTester tester,
    CommandSoundPlayer player,
    int code,
  ) async {
    player.play(AppSound.tick);
    await tester.pump();
    programs.processes.last.end(code);
    await tester.pump();
  }

  setUp(() => programs = FakePrograms());

  testWidgets('the Mac plays with afplay', (tester) async {
    await playWith(tester, playerOf('macos'), 0);

    expect(programs.asked, [
      ['afplay', '/sounds/tick.wav'],
    ]);
  });

  testWidgets('a program that is missing gives the same sound to the next, and '
      'nobody looks for it again', (tester) async {
    programs.missing.addAll(['paplay', 'pw-play']);
    final player = playerOf('linux')..play(AppSound.pickUp);
    await tester.pump();
    expect(programs.asked, [
      ['paplay', '/sounds/pick_up.wav'],
      ['pw-play', '/sounds/pick_up.wav'],
      ['aplay', '-q', '/sounds/pick_up.wav'],
    ]);
    programs.processes.single.end(0);

    programs.asked.clear();
    await playWith(tester, player, 0);

    expect(askedPrograms(), ['aplay']);
  });

  testWidgets('with no program at all, nobody looks for one again', (
    tester,
  ) async {
    programs.missing.addAll(['paplay', 'pw-play', 'aplay']);
    final player = playerOf('linux')..play(AppSound.tick);
    await tester.pump();
    expect(programs.asked, hasLength(3));

    player.play(AppSound.tick);
    await tester.pump();

    expect(programs.asked, hasLength(3));
  });

  testWidgets('a sound that fails when no program is left breaks nothing', (
    tester,
  ) async {
    final player = playerOf('macos')..play(AppSound.tick);
    await tester.pump();
    programs.missing.add('afplay');
    player.play(AppSound.save);
    await tester.pump();

    programs.processes.single.end(1);
    await tester.pump();
    player.play(AppSound.tick);
    await tester.pump();

    expect(programs.asked, hasLength(2));
  });

  testWidgets(
    'two sounds together that miss a program take out only that one',
    (tester) async {
      programs.missing.add('paplay');
      playerOf('linux')
        ..play(AppSound.tick)
        ..play(AppSound.save);
      await tester.pump();

      expect(
        [for (final process in programs.processes) process.command],
        [
          ['pw-play', '/sounds/tick.wav'],
          ['pw-play', '/sounds/save.wav'],
        ],
      );
      for (final process in programs.processes) {
        process.end(0);
      }
      await tester.pump();
    },
  );

  testWidgets('a program that fails gives the next sound to the next, and the '
      'last to the first', (tester) async {
    final player = playerOf('linux');

    for (var time = 0; time < 4; time++) {
      await playWith(tester, player, 1);
    }

    expect(askedPrograms(), ['paplay', 'pw-play', 'aplay', 'paplay']);
  });

  testWidgets('two sounds that fail together pass the turn once', (
    tester,
  ) async {
    final player = playerOf('linux')
      ..play(AppSound.tick)
      ..play(AppSound.save);
    await tester.pump();
    for (final process in programs.processes) {
      process.end(1);
    }
    await tester.pump();

    await playWith(tester, player, 0);

    expect(askedPrograms(), ['paplay', 'paplay', 'pw-play']);
  });

  group('a program that played once stays', () {
    testWidgets('when it fails later', (tester) async {
      final player = playerOf('linux');

      for (final code in [0, 1, 1]) {
        await playWith(tester, player, code);
      }

      expect(askedPrograms(), ['paplay', 'paplay', 'paplay']);
    });

    testWidgets('when it does not start later', (tester) async {
      final player = playerOf('linux');
      await playWith(tester, player, 0);

      programs.missing.add('paplay');
      player.play(AppSound.save);
      await tester.pump();
      programs.missing.clear();
      await playWith(tester, player, 0);

      expect(askedPrograms(), ['paplay', 'paplay', 'paplay']);
    });
  });

  testWidgets('in the Mac, a first sound that fails does not silence the '
      'second', (tester) async {
    final player = playerOf('macos');

    await playWith(tester, player, 1);
    await playWith(tester, player, 0);

    expect(askedPrograms(), ['afplay', 'afplay']);
  });
}
