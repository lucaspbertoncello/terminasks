import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:terminasks/app/sound/sound_device.dart';
import 'package:terminasks/app/sound/sound_loop.dart';
import 'package:terminasks/app/sound/sound_voices.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

typedef _Prepare = SoundDeviceOpener Function(Map<AppSound, Uint8List> samples);

/// What the isolate starts with. It answers with the port of the requests.
typedef _Beginning = ({
  SendPort answer,
  Map<AppSound, TransferableTypedData> samples,
  _Prepare prepare,
});

typedef _Request = ({AppSound sound, DateTime askedAt});

/// Plays [samples] in an isolate of its own: opening an output takes long
/// enough to be seen on the screen.
///
/// [prepare] runs there, once: it is a top-level function. When it throws, or
/// the isolate does not start, the player is silent.
Future<SoundPlayer> startSoundIsolate(
  Map<AppSound, Uint8List> samples, {
  required SoundDeviceOpener Function(Map<AppSound, Uint8List> samples) prepare,
}) async {
  final answer = ReceivePort();
  try {
    await Isolate.spawn(
      _run,
      (
        answer: answer.sendPort,
        samples: samples.map(
          (sound, bytes) =>
              MapEntry(sound, TransferableTypedData.fromList([bytes])),
        ),
        prepare: prepare,
      ),
      // An isolate that ends before it answers sends null.
      onExit: answer.sendPort,
      debugName: 'sounds',
    );
    final Object? requests = await answer.first;
    if (requests is SendPort) {
      return (AppSound sound) {
        final _Request request = (sound: sound, askedAt: DateTime.now());
        requests.send(request);
      };
    }
  } on IsolateSpawnException {
    // A computer without room for the isolate goes on in silence.
  } finally {
    answer.close();
  }
  return (_) {};
}

void _run(_Beginning beginning) {
  // No error of the sounds reaches the app or the console: the sound that
  // failed is silent, and the next one is played as always. One in the
  // beginning leaves no port open, and the isolate ends.
  runZonedGuarded(() => _listen(beginning), (_, _) {});
}

void _listen(_Beginning beginning) {
  final open = beginning.prepare(
    beginning.samples.map(
      (sound, bytes) => MapEntry(sound, bytes.materialize().asUint8List()),
    ),
  );
  final watch = Stopwatch()..start();
  final loop = SoundLoop(
    voices: SoundVoices(open: open, elapsed: () => watch.elapsed),
    now: DateTime.now,
  );
  final requests = ReceivePort()
    ..listen((message) {
      final (:sound, :askedAt) = message as _Request;
      loop.play(sound, askedAt: askedAt);
    });
  beginning.answer.send(requests.sendPort);
}
