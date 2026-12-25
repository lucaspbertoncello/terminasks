import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/command_sound_player.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/fakes/fake_programs.dart';

void main() {
  late FakePrograms programs;
  late CommandSoundPlayer player;

  void playTimes(int times) {
    for (var time = 0; time < times; time++) {
      player.play(AppSound.tick);
    }
  }

  Future<void> endAll(WidgetTester tester) async {
    for (final process in programs.processes) {
      process.end(0);
    }
    await tester.pump();
  }

  setUp(() {
    programs = FakePrograms();
    player = CommandSoundPlayer(
      commands: const [
        ['first'],
        ['second'],
      ],
      directory: '/sounds',
      start: programs.start,
    );
  });

  group('CommandSoundPlayer plays up to four sounds', () {
    testWidgets('counting from when they are asked', (tester) async {
      final gate = programs.gate = Completer();

      playTimes(5);
      await tester.pump();
      expect(programs.asked, hasLength(4));

      gate.complete();
      await tester.pump();
      expect(programs.processes, hasLength(4));
      await endAll(tester);
    });

    testWidgets('and one that ends gives its place to the next', (
      tester,
    ) async {
      playTimes(4);
      await tester.pump();
      programs.processes.removeAt(0).end(0);
      await tester.pump();

      playTimes(2);
      await tester.pump();

      expect(programs.asked, hasLength(5));
      await endAll(tester);
    });

    testWidgets('and one with no program gives its place back', (tester) async {
      // The first is proven, so nobody tries the second in its place.
      playTimes(1);
      await tester.pump();
      await endAll(tester);
      programs.processes.clear();
      programs.missing.add('first');
      playTimes(4);
      await tester.pump();
      expect(programs.processes, isEmpty);
      programs.missing.clear();

      playTimes(4);
      await tester.pump();

      expect(programs.processes, hasLength(4));
      await endAll(tester);
    });
  });

  group('CommandSoundPlayer closes a program that passes 5 s', () {
    testWidgets('and not before', (tester) async {
      playTimes(1);
      await tester.pump();

      await tester.pump(const Duration(milliseconds: 4999));
      expect(programs.processes.single.kills, 0);
      await tester.pump(const Duration(milliseconds: 1));
      expect(programs.processes.single.kills, 1);
      await endAll(tester);
    });

    testWidgets('and gives the next sound to the next, without waiting for it '
        'to end', (tester) async {
      playTimes(1);
      await tester.pump(const Duration(seconds: 5));

      playTimes(1);
      await tester.pump();

      expect(programs.asked.last.first, 'second');
      await endAll(tester);
    });

    testWidgets('and gives the next sound to the next, even if it then ends '
        'well', (tester) async {
      playTimes(1);
      await tester.pump(const Duration(seconds: 5));
      await endAll(tester);

      playTimes(1);
      await tester.pump();

      expect(programs.asked.last.first, 'second');
      programs.processes.last.end(0);
      await tester.pump();
    });

    testWidgets('and its place is taken until it really ends', (tester) async {
      playTimes(4);
      await tester.pump(const Duration(seconds: 5));

      playTimes(1);
      await tester.pump();
      expect(programs.asked, hasLength(4));

      await endAll(tester);
      playTimes(1);
      await tester.pump();
      expect(programs.asked, hasLength(5));
      programs.processes.last.end(0);
      await tester.pump();
    });

    testWidgets('and one that ended well before is left alone', (tester) async {
      playTimes(1);
      await tester.pump();
      await endAll(tester);

      await tester.pump(const Duration(seconds: 6));

      expect(programs.processes.single.kills, 0);
    });
  });

  testWidgets('CommandSoundPlayer closes the input of the program and reads '
      'its outputs to the end', (tester) async {
    playTimes(1);
    await tester.pump();

    expect(programs.processes.single.isInputClosed, isTrue);
    expect(programs.processes.single.outputsRead, 2);
    await endAll(tester);
  });

  testWidgets('CommandSoundPlayer does not mind a broken input or output', (
    tester,
  ) async {
    programs.isBroken = true;
    playTimes(1);
    await tester.pump();
    await endAll(tester);

    playTimes(1);
    await tester.pump();

    expect(programs.processes, hasLength(2));
    programs.processes.last.end(0);
    await tester.pump();
  });
}
