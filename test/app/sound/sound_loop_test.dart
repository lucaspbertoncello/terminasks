import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/sound_device.dart';
import 'package:terminasks/app/sound/sound_loop.dart';
import 'package:terminasks/app/sound/sound_voices.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

void main() {
  late DateTime now;
  late List<String> played;
  late SoundLoop loop;

  /// Plays in outputs that end at once. The first takes 300 ms to open.
  SoundDevice open() {
    now = now.add(const Duration(milliseconds: 300));
    return _EndingDevice(played);
  }

  setUp(() {
    now = DateTime.utc(2026, 12, 24, 14, 36);
    played = [];
  });

  /// Runs [body] with a loop, and then waits until nothing is open.
  void testLoop(String description, void Function(DateTime start) body) {
    testWidgets(description, (tester) async {
      loop = SoundLoop(
        voices: SoundVoices(
          open: open,
          elapsed: () => Duration(milliseconds: now.millisecondsSinceEpoch),
        ),
        now: () => now,
      );
      body(now);
      now = now.add(const Duration(minutes: 1));
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testLoop('SoundLoop plays once what was repeated while the output opened', (
    start,
  ) {
    for (var time = 0; time < 10; time++) {
      final askedAt = start.add(Duration(milliseconds: time * 15));
      loop.play(AppSound.tick, askedAt: askedAt);
    }

    expect(played, ['tick']);
  });

  testLoop('SoundLoop plays two different sounds asked together', (start) {
    loop
      ..play(AppSound.create, askedAt: start)
      ..play(AppSound.ignite, askedAt: start);

    expect(played, ['create', 'ignite']);
  });

  testLoop('SoundLoop plays again a sound after another one, even late', (
    start,
  ) {
    loop
      ..play(AppSound.tick, askedAt: start)
      ..play(AppSound.drop, askedAt: start)
      ..play(AppSound.tick, askedAt: start);

    expect(played, ['tick', 'drop', 'tick']);
  });

  testLoop('SoundLoop plays a repeated sound that waited up to 100 ms', (
    start,
  ) {
    loop.play(AppSound.tick, askedAt: start);

    loop
      ..play(
        AppSound.tick,
        askedAt: now.subtract(const Duration(milliseconds: 101)),
      )
      ..play(
        AppSound.tick,
        askedAt: now.subtract(const Duration(milliseconds: 100)),
      );

    expect(played, ['tick', 'tick']);
  });
}

/// An output where each sound ends at once.
final class _EndingDevice implements SoundDevice {
  _EndingDevice(this._played);

  final List<String> _played;

  @override
  bool get isPlaying => false;

  @override
  bool play(AppSound sound) {
    _played.add(sound.name);
    return true;
  }

  @override
  void stop() {}

  @override
  void close() {}
}
