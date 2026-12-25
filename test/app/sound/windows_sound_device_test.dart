@TestOn('windows')
library;

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/sound_device.dart';
import 'package:terminasks/app/sound/windows_sound_device.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:win32/win32.dart' show waveOutGetNumDevs;

import '../../support/fakes/counting_allocator.dart';
import '../../support/platform/process_handles.dart';

/// 20 ms and 500 ms of silence, at 96 bytes for each millisecond.
const int _shortBytes = 20 * 96;
const int _longBytes = 500 * 96;

/// How many outputs are opened and closed to see whether one stays open.
const int _closings = 10;

/// Silence in the place of every sound but `create`, which has no samples.
final Map<AppSound, Uint8List> _silence = {
  for (final sound in AppSound.values)
    if (sound != AppSound.create)
      sound: Uint8List(sound == AppSound.dayTurn ? _longBytes : _shortBytes),
};

/// Plays [sound] on [device] and waits until it ends, or gives up after 3 s.
///
/// The time that playing itself takes counts too.
Future<Duration> _timeUntilItEnds(SoundDevice device, AppSound sound) async {
  final watch = Stopwatch()..start();
  expect(device.play(sound), isTrue);
  expect(device.isPlaying, isTrue);
  while (device.isPlaying && watch.elapsed < const Duration(seconds: 3)) {
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
  return watch.elapsed;
}

void main() {
  final hasOutput = waveOutGetNumDevs() > 0;
  final skipSilent = hasOutput ? false : 'this computer has no output of sound';

  late CountingAllocator allocator;
  late SoundDeviceOpener open;

  SoundDevice openHere() {
    return open() ?? fail('The computer has an output, and it did not open');
  }

  // Closed with no stop before, as the voices do.
  Future<void> playAndClose(AppSound sound, {required bool waits}) async {
    final device = openHere();
    if (waits) {
      await _timeUntilItEnds(device, sound);
    } else {
      expect(device.play(sound), isTrue);
    }
    device.close();
  }

  setUp(() {
    allocator = CountingAllocator();
    // After the outputs are closed: what is added last runs first.
    addTearDown(allocator.freeAll);
    open = windowsSoundDevices(_silence, allocator: allocator);
  });

  group('in a computer with an output', () {
    late SoundDevice device;

    setUp(() {
      device = openHere();
      addTearDown(device.close);
    });

    test('a short sound plays and ends', () async {
      expect(device.isPlaying, isFalse);

      final time = await _timeUntilItEnds(device, AppSound.tick);

      expect(time.inMilliseconds, lessThan(250));
    });

    test('a long sound takes the time of its samples', () async {
      final time = await _timeUntilItEnds(device, AppSound.dayTurn);

      expect(time.inMilliseconds, inInclusiveRange(400, 900));
    });

    test('a sound without samples plays nothing', () {
      expect(device.play(AppSound.create), isTrue);
      expect(device.isPlaying, isFalse);
    });

    test('the same output plays again after a sound ends', () async {
      await _timeUntilItEnds(device, AppSound.tick);

      expect(device.play(AppSound.dayTurn), isTrue);
      expect(device.isPlaying, isTrue);
    });

    test('the same output plays again after it stops', () {
      device
        ..play(AppSound.dayTurn)
        ..stop();
      expect(device.isPlaying, isFalse);

      expect(device.play(AppSound.dayTurn), isTrue);
      expect(device.isPlaying, isTrue);
    });
  }, skip: skipSilent);

  test('a computer without an output refuses, and nothing breaks', () {
    final device = open();
    if (device != null) {
      addTearDown(device.close);
    }

    expect(device?.play(AppSound.tick) ?? false, isFalse);
  }, skip: hasOutput ? 'this computer has an output of sound' : false);

  test('the copy in the memory has the samples of each sound', () {
    final other = CountingAllocator();
    addTearDown(other.freeAll);
    final samples = {
      AppSound.tick: Uint8List.fromList([1, 2, 3, 4]),
      AppSound.fly: Uint8List.fromList([250, 6]),
    };

    windowsSoundDevices(samples, allocator: other);

    expect(other.contents, samples.values);
  });

  test('only the copy of the samples stays in the memory', () {
    final copies = allocator.held;
    expect(
      copies,
      [for (final samples in _silence.values) samples.length]..sort(),
    );

    for (var time = 0; time < 10; time++) {
      open()
        ?..play(AppSound.dayTurn)
        ..stop()
        ..close();
    }

    expect(allocator.taken, greaterThan(copies.length));
    expect(allocator.held, copies);
  });

  test('closing after a sound, or in the middle, leaves no memory', () async {
    final copies = allocator.held;

    for (var time = 0; time < 5; time++) {
      await playAndClose(AppSound.tick, waits: true);
      await playAndClose(AppSound.dayTurn, waits: false);
    }

    expect(allocator.held, copies);
  }, skip: skipSilent);

  test('closing gives the output back to Windows', () async {
    // The first one also loads what Windows keeps for the next ones.
    await playAndClose(AppSound.tick, waits: false);
    final before = processHandles();

    for (var time = 0; time < _closings; time++) {
      await playAndClose(AppSound.dayTurn, waits: false);
    }

    // An output that stays open holds more than ten.
    expect(processHandles() - before, lessThan(_closings));
  }, skip: skipSilent);
}
