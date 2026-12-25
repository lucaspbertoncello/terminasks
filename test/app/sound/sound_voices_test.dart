import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/sound_device.dart';
import 'package:terminasks/app/sound/sound_voices.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/fakes/fake_sound_device.dart';

void main() {
  late Duration now;
  late List<FakeSoundDevice> opened;
  // What the next openings give, in order; after them, outputs that work.
  late List<FakeSoundDevice?> next;
  late int attempts;
  late SoundVoices voices;

  SoundDevice? open() {
    attempts++;
    final device = next.isEmpty ? FakeSoundDevice() : next.removeAt(0);
    if (device != null) {
      opened.add(device);
    }
    return device;
  }

  void playAll(Iterable<AppSound> sounds) => sounds.forEach(voices.play);

  List<List<String>> calls() => [for (final device in opened) device.calls];

  setUp(() {
    now = Duration.zero;
    opened = [];
    next = [];
    attempts = 0;
    voices = SoundVoices(open: open, elapsed: () => now);
  });

  group('SoundVoices.play', () {
    test('opens an output only for the first sound', () {
      expect(voices.isOpen, isFalse);
      expect(attempts, 0);

      voices.play(AppSound.tick);

      expect(calls(), [
        ['tick'],
      ]);
      expect(voices.isOpen, isTrue);
    });

    test('opens another output while the first one plays', () {
      playAll([AppSound.fly, AppSound.tick]);

      expect(calls(), [
        ['fly'],
        ['tick'],
      ]);
      expect([for (final device in opened) device.isPlaying], [true, true]);
    });

    test('uses again the output that ended', () {
      voices.play(AppSound.fly);
      opened.single.isPlaying = false;

      voices.play(AppSound.tick);

      expect(calls(), [
        ['fly', 'tick'],
      ]);
    });

    test('gives the fifth sound to the output that started first', () {
      playAll([AppSound.fly, AppSound.open, AppSound.save, AppSound.drop]);

      voices.play(AppSound.tick);

      expect(calls(), [
        ['fly', 'stop', 'tick'],
        ['open'],
        ['save'],
        ['drop'],
      ]);
    });

    test('counts the start of the last sound of each output', () {
      playAll([AppSound.fly, AppSound.open, AppSound.save, AppSound.drop]);
      opened.first.isPlaying = false;
      voices.play(AppSound.create);

      voices.play(AppSound.tick);

      expect(calls(), [
        ['fly', 'create'],
        ['open', 'stop', 'tick'],
        ['save'],
        ['drop'],
      ]);
    });
  });

  group('SoundVoices without an output', () {
    test('stays silent, and tries again 5 s later', () {
      next = [null];
      voices.play(AppSound.tick);
      expect(voices.isOpen, isFalse);

      now = const Duration(milliseconds: 4999);
      voices.play(AppSound.drop);
      expect(attempts, 1);

      now = const Duration(seconds: 5);
      voices.play(AppSound.save);
      expect(attempts, 2);
      expect(calls(), [
        ['save'],
      ]);
    });

    test('waits 5 s again when it is refused again', () {
      next = [null, null];
      voices.play(AppSound.tick);
      now = const Duration(seconds: 5);
      voices.play(AppSound.drop);

      now = const Duration(seconds: 9);
      voices.play(AppSound.save);

      expect(attempts, 2);
    });

    test('still plays on the output that is open', () {
      next = [FakeSoundDevice(), null];
      playAll([AppSound.fly, AppSound.tick]);
      opened.single.isPlaying = false;

      voices.play(AppSound.save);

      expect(attempts, 2);
      expect(calls(), [
        ['fly', 'save'],
      ]);
    });
  });

  group('SoundVoices with an output that refuses', () {
    test('closes it and plays on a new one', () {
      voices.play(AppSound.fly);
      opened.single
        ..isPlaying = false
        ..refuses = true;

      voices.play(AppSound.tick);

      expect(calls(), [
        ['fly', 'tick', 'close'],
        ['tick'],
      ]);
    });

    test('tries only once more, and then waits 5 s', () {
      next = [FakeSoundDevice(refuses: true), FakeSoundDevice(refuses: true)];
      voices.play(AppSound.tick);
      expect(calls(), [
        ['tick', 'close'],
        ['tick', 'close'],
      ]);
      expect(voices.isOpen, isFalse);

      now = const Duration(milliseconds: 4999);
      voices.play(AppSound.drop);
      expect(attempts, 2);

      now = const Duration(seconds: 5);
      voices.play(AppSound.save);
      expect(calls().last, ['save']);
    });
  });
}
