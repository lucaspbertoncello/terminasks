import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/load_sounds.dart';
import 'package:terminasks/app/sound/wav_samples.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// The files of the app, with some of them [changed]: null is one that is
/// missing.
final class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.changed);

  final Map<String, Uint8List?> changed;

  @override
  Future<ByteData> load(String key) async {
    final bytes = changed.containsKey(key)
        ? changed[key]
        : File(key).readAsBytesSync();
    if (bytes == null) {
      throw FlutterError('Unable to load asset: "$key".');
    }
    return ByteData.sublistView(bytes);
  }
}

/// The samples of [sound] in its file.
Uint8List _samplesOf(AppSound sound) {
  return wavSamples(
    File('assets/sounds/${sound.fileName}.wav').readAsBytesSync(),
  );
}

void main() {
  test('loadSounds reads every sound that the app takes with it', () async {
    final sounds = await loadSounds(rootBundle);

    expect(sounds.keys, AppSound.values);
    for (final MapEntry(key: sound, value: samples) in sounds.entries) {
      expect(samples, _samplesOf(sound), reason: sound.name);
    }
  });

  test('loadSounds leaves out only the sound that is missing', () async {
    final sounds = await loadSounds(
      _FakeBundle({'assets/sounds/tick.wav': null}),
    );

    expect(
      sounds.keys,
      AppSound.values.where((sound) => sound != AppSound.tick),
    );
  });

  test('loadSounds leaves out only the sound of another format', () async {
    final sounds = await loadSounds(
      _FakeBundle({'assets/sounds/pick_up.wav': Uint8List(100)}),
    );

    expect(
      sounds.keys,
      AppSound.values.where((sound) => sound != AppSound.pickUp),
    );
  });
}
