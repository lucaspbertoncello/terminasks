import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/sound_device.dart';
import 'package:terminasks/app/sound/sound_loop.dart';
import 'package:terminasks/app/sound/sound_voices.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/fakes/fake_sound_device.dart';

void main() {
  late List<FakeSoundDevice> opened;
  // How many times the voices looked at the time: they do it in every check.
  late int looks;

  /// A loop over outputs that [open] gives, in the time of the test.
  ///
  /// The test fails if a timer is still there when it ends.
  SoundLoop loopOf(WidgetTester tester, {SoundDeviceOpener? open}) {
    final clock = tester.binding.clock;
    final beginning = clock.now();
    return SoundLoop(
      voices: SoundVoices(
        open:
            open ??
            () {
              final device = FakeSoundDevice();
              opened.add(device);
              return device;
            },
        elapsed: () {
          looks++;
          return clock.now().difference(beginning);
        },
      ),
      now: clock.now,
    );
  }

  setUp(() {
    opened = [];
    looks = 0;
  });

  group('SoundLoop closes the outputs', () {
    testWidgets('65 s after the last sound, and then rests', (tester) async {
      final loop = loopOf(tester);
      final now = tester.binding.clock.now;
      loop.play(AppSound.fly, askedAt: now());
      opened.single.isPlaying = false;
      await tester.pump(const Duration(seconds: 3));
      loop.play(AppSound.tick, askedAt: now());
      opened.single.isPlaying = false;

      await tester.pump(const Duration(seconds: 59));
      expect(opened.single.isClosed, isFalse);
      await tester.pump(const Duration(seconds: 6));
      expect(opened.single.isClosed, isTrue);

      final before = looks;
      await tester.pump(const Duration(minutes: 5));
      expect(looks, before);
    });

    testWidgets('again after a sound that comes later', (tester) async {
      final loop = loopOf(tester);
      final now = tester.binding.clock.now;
      loop.play(AppSound.fly, askedAt: now());
      opened.single.isPlaying = false;
      await tester.pump(const Duration(seconds: 65));

      loop.play(AppSound.tick, askedAt: now());
      expect(opened, hasLength(2));
      opened.last.isPlaying = false;
      expect(opened.last.isClosed, isFalse);

      await tester.pump(const Duration(seconds: 65));
      expect(opened.last.isClosed, isTrue);
    });

    testWidgets('that never end, within 5 s of being stuck', (tester) async {
      loopOf(tester).play(AppSound.fly, askedAt: tester.binding.clock.now());

      await tester.pump(const Duration(milliseconds: 4999));
      expect(opened.single.isClosed, isFalse);
      await tester.pump(const Duration(milliseconds: 1));
      expect(opened.single.isClosed, isTrue);
    });
  });

  testWidgets('SoundLoop checks nothing in a computer without an output', (
    tester,
  ) async {
    var attempts = 0;
    final loop = loopOf(
      tester,
      open: () {
        attempts++;
        return null;
      },
    );
    loop.play(AppSound.fly, askedAt: tester.binding.clock.now());
    expect(attempts, 1);

    final before = looks;
    await tester.pump(const Duration(minutes: 5));
    expect(looks, before);
  });
}
