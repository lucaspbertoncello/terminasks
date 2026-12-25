import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/oracle/oracle_file.dart';

/// The file of each sound, written again on purpose: a swap of two of them is
/// heard, and no other test tells it.
const Map<AppSound, String> _files = {
  AppSound.tick: 'tick',
  AppSound.navigate: 'navigate',
  AppSound.pickUp: 'pick_up',
  AppSound.drop: 'drop',
  AppSound.fly: 'fly',
  AppSound.complete: 'complete',
  AppSound.reopen: 'reopen',
  AppSound.create: 'create',
  AppSound.save: 'save',
  AppSound.delete: 'delete',
  AppSound.open: 'open',
  AppSound.close: 'close',
  AppSound.error: 'error',
  AppSound.dayTurn: 'day_turn',
  AppSound.lateArrival: 'late_arrival',
  AppSound.soundOn: 'sound_on',
  AppSound.ignite: 'ignite',
  AppSound.blowOut: 'blow_out',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('there is one sound for each file of today', () {
    final files = readOracleFile('sounds.json') as Map<String, Object?>;

    expect([
      for (final sound in AppSound.values) sound.fileName,
    ], unorderedEquals(files.keys));
  });

  test('each sound has its own file', () {
    expect({
      for (final sound in AppSound.values) sound: sound.fileName,
    }, _files);
  });

  test('the app carries the file of each sound', () async {
    for (final sound in AppSound.values) {
      final file = await rootBundle.load('assets/sounds/${sound.fileName}.wav');

      expect(file.lengthInBytes, greaterThan(0), reason: sound.fileName);
    }
  });
}
