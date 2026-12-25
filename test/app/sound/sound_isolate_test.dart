import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/sound_device.dart';
import 'package:terminasks/app/sound/sound_isolate.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// The name by which the other isolate finds the test.
const String _name = 'terminasks sound_isolate_test';

/// What the test hears when the isolate ends.
const String _ended = 'ended';

/// What the test hears when an output is closed.
const String _closed = 'closed';

/// What the test hears when nobody closed the output in [_closingLimit].
const String _stillOpen = 'still open';

/// Longer than the 5 s until the open outputs are checked.
const Duration _closingLimit = Duration(seconds: 15);

/// Longer than what a repeated sound may wait.
const Duration _slowOpening = Duration(milliseconds: 300);

final Map<AppSound, Uint8List> _samples = {
  AppSound.tick: Uint8List.fromList([1, 2, 3, 4]),
  AppSound.fly: Uint8List.fromList([250, 6]),
};

/// Tells the test which isolate this is, and gives the way to tell more.
SendPort _meetTest() {
  final test = IsolateNameServer.lookupPortByName(_name);
  if (test == null) {
    throw StateError('The test is gone');
  }
  Isolate.current.addOnExitListener(test, response: _ended);
  test.send(Isolate.current);
  return test;
}

SoundDeviceOpener _prepare(Map<AppSound, Uint8List> samples) {
  final test = _meetTest();
  return () => _TellingDevice(test);
}

SoundDeviceOpener _prepareStuck(Map<AppSound, Uint8List> samples) {
  final test = _meetTest();
  return () => _TellingDevice(test, isPlaying: true);
}

SoundDeviceOpener _prepareTellingSamples(Map<AppSound, Uint8List> samples) {
  _meetTest().send(samples);
  return () => null;
}

SoundDeviceOpener _prepareSlowly(Map<AppSound, Uint8List> samples) {
  final test = _meetTest();
  return () {
    sleep(_slowOpening);
    return _TellingDevice(test);
  };
}

SoundDeviceOpener _prepareBadly(Map<AppSound, Uint8List> samples) {
  _meetTest();
  throw StateError('This computer cannot play');
}

/// An output that tells the test what it plays and when it is closed, and
/// breaks with `error`.
final class _TellingDevice implements SoundDevice {
  _TellingDevice(this._test, {this.isPlaying = false});

  final SendPort _test;

  @override
  final bool isPlaying;

  @override
  bool play(AppSound sound) {
    if (sound == AppSound.error) {
      throw StateError('This output is broken');
    }
    _test.send(sound.name);
    return true;
  }

  @override
  void stop() {}

  @override
  void close() => _test.send(_closed);
}

void main() {
  late StreamIterator<Object?> told;
  Isolate? isolate;

  Future<Object?> next() async {
    expect(await told.moveNext(), isTrue);
    return told.current;
  }

  /// Waits for the isolate to say which one it is, to end it with the test.
  Future<void> meetIsolate() async => isolate = await next() as Isolate;

  setUp(() {
    isolate = null;
    final port = ReceivePort();
    IsolateNameServer.registerPortWithName(port.sendPort, _name);
    told = StreamIterator(port);
    addTearDown(() async {
      isolate?.kill(priority: Isolate.immediate);
      while (isolate != null && await next() != _ended) {}
      IsolateNameServer.removePortNameMapping(_name);
      await told.cancel();
    });
  });

  test('the isolate prepares with the whole samples', () async {
    await startSoundIsolate(_samples, prepare: _prepareTellingSamples);
    await meetIsolate();

    expect(await next(), _samples);
  });

  test('the sounds play in the order they were asked', () async {
    final play = await startSoundIsolate(_samples, prepare: _prepare);
    await meetIsolate();

    play(AppSound.create);
    play(AppSound.ignite);

    expect([await next(), await next()], ['create', 'ignite']);
  });

  test('a sound that breaks does not stop the next one', () async {
    final play = await startSoundIsolate(_samples, prepare: _prepare);
    await meetIsolate();

    play(AppSound.error);
    play(AppSound.tick);

    expect(await next(), 'tick');
  });

  test('a sound goes with the time it was asked', () async {
    final play = await startSoundIsolate(_samples, prepare: _prepareSlowly);
    await meetIsolate();

    for (var time = 0; time < 5; time++) {
      play(AppSound.tick);
    }
    play(AppSound.save);

    expect([await next(), await next()], ['tick', 'save']);
  });

  test('an output that never ends is closed by itself', () async {
    final play = await startSoundIsolate(_samples, prepare: _prepareStuck);
    await meetIsolate();
    final test = IsolateNameServer.lookupPortByName(_name);
    final limit = Timer(_closingLimit, () => test?.send(_stillOpen));
    addTearDown(limit.cancel);

    play(AppSound.tick);

    expect([await next(), await next()], ['tick', _closed]);
  });

  test('without a way to play, the player is silent and the isolate ends '
      'by itself', () async {
    final play = await startSoundIsolate(_samples, prepare: _prepareBadly);
    await meetIsolate();

    expect(() => play(AppSound.tick), returnsNormally);
    expect(await next(), _ended);
    isolate = null;
  });
}
