import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/sound_voices.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/fakes/fake_sound_device.dart';

void main() {
  late Duration now;
  late List<FakeSoundDevice> opened;
  late SoundVoices voices;

  List<List<String>> calls() => [for (final device in opened) device.calls];

  void endAll() {
    for (final device in opened) {
      device.isPlaying = false;
    }
  }

  setUp(() {
    now = Duration.zero;
    opened = [];
    voices = SoundVoices(
      open: () {
        final device = FakeSoundDevice();
        opened.add(device);
        return device;
      },
      elapsed: () => now,
    );
  });

  group('SoundVoices.closeIdle', () {
    test('does nothing while nothing was opened', () {
      now = const Duration(hours: 1);

      voices.closeIdle();

      expect(voices.isOpen, isFalse);
      expect(opened, isEmpty);
    });

    test('closes nothing 59 s after the last sound', () {
      voices.play(AppSound.fly);
      endAll();
      now = const Duration(seconds: 10);
      voices.play(AppSound.tick);
      endAll();

      now = const Duration(seconds: 69);
      voices.closeIdle();

      expect(calls(), [
        ['fly', 'tick'],
      ]);
    });

    test('counts the minute from the last sound of any output', () {
      voices
        ..play(AppSound.fly)
        ..play(AppSound.tick);
      endAll();
      now = const Duration(seconds: 10);
      voices.play(AppSound.save);
      endAll();

      now = const Duration(seconds: 69);
      voices.closeIdle();

      expect(calls(), [
        ['fly', 'save'],
        ['tick'],
      ]);
    });

    test('closes everything 1 minute after the last sound', () {
      voices
        ..play(AppSound.fly)
        ..play(AppSound.tick);
      endAll();

      now = const Duration(minutes: 1);
      voices.closeIdle();

      expect(calls(), [
        ['fly', 'close'],
        ['tick', 'close'],
      ]);
      expect(voices.isOpen, isFalse);

      voices.play(AppSound.save);
      expect(calls().last, ['save']);
      expect(voices.isOpen, isTrue);
    });

    test('leaves alone what is playing', () {
      voices.play(AppSound.fly);

      now = const Duration(milliseconds: 2999);
      voices.closeIdle();

      expect(opened.single.isPlaying, isTrue);
      expect(opened.single.isClosed, isFalse);
    });
  });

  group('an output that still plays 3 s after it started', () {
    test('is closed by the next sound, which plays on another', () {
      voices.play(AppSound.fly);

      now = const Duration(seconds: 3);
      voices.play(AppSound.tick);

      expect(calls(), [
        ['fly', 'close'],
        ['tick'],
      ]);
    });

    test('is closed by closeIdle, and the others stay', () {
      voices
        ..play(AppSound.fly)
        ..play(AppSound.tick);
      opened.first.isPlaying = false;

      now = const Duration(seconds: 3);
      voices.closeIdle();

      expect(calls(), [
        ['fly'],
        ['tick', 'close'],
      ]);
      expect(voices.isOpen, isTrue);
    });

    test('does not take the place of a sound that just started', () {
      voices.play(AppSound.fly);
      now = const Duration(seconds: 2);
      voices.play(AppSound.tick);

      now = const Duration(seconds: 3);
      voices.play(AppSound.save);

      expect(calls(), [
        ['fly', 'close'],
        ['tick'],
        ['save'],
      ]);
    });
  });
}
