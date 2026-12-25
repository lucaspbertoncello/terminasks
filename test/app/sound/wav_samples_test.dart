import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/wav_samples.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/oracle/oracle_file.dart';

/// 48,000 samples of 2 bytes in a second.
const int _bytesInMillisecond = 96;

/// How far a file may be from the length that was measured: 2 ms.
const int _slack = 192;

/// Where each text and each number is in the header of a file.
const int _kindAt = 8;
const int _formatAt = 12;
const int _codeAt = 20;
const int _channelsAt = 22;
const int _hertzAt = 24;
const int _bitsAt = 34;
const int _dataAt = 36;
const int _headerLength = 44;

Uint8List _fileOf(AppSound sound) {
  return File('assets/sounds/${sound.fileName}.wav').readAsBytesSync();
}

/// The file of a sound of the app, after [change] wrote over it.
Uint8List _changed(void Function(ByteData file) change) {
  final file = _fileOf(AppSound.tick);
  change(ByteData.sublistView(file));
  return file;
}

void main() {
  group('wavSamples gives the whole sound', () {
    final measured = readOracleFile('sounds.json') as Map<String, Object?>;

    for (final sound in AppSound.values) {
      test(sound.fileName, () {
        final today = measured[sound.fileName] as Map<String, Object?>;
        final milliseconds = today['milliseconds'] as int;

        final samples = wavSamples(_fileOf(sound));

        expect(
          samples.length,
          closeTo(milliseconds * _bytesInMillisecond, _slack),
        );
      });
    }
  });

  test('wavSamples leaves the header out and keeps every sample', () {
    final file = _fileOf(AppSound.tick);

    expect(wavSamples(file), file.sublist(_headerLength));
  });

  test('wavSamples reads a file that is a piece of a longer list', () {
    final file = _fileOf(AppSound.tick);
    final longer = Uint8List.fromList([1, 2, 3, ...file]);

    expect(wavSamples(Uint8List.sublistView(longer, 3)), wavSamples(file));
  });

  test('wavSamples leaves out what comes after the samples', () {
    final file = _fileOf(AppSound.tick);
    final tagged = Uint8List.fromList([...file, ...'LIST'.codeUnits]);

    expect(wavSamples(tagged), wavSamples(file));
  });

  group('wavSamples refuses', () {
    final tick = _fileOf(AppSound.tick);
    final refused = {
      'an empty file': Uint8List(0),
      'a header that was cut': tick.sublist(0, _headerLength - 1),
      'samples that were cut': tick.sublist(0, tick.length - 2),
      'what is not a sound': _changed((file) => file.setUint8(0, 0)),
      'another kind of file': _changed((file) => file.setUint8(_kindAt, 0)),
      'a format that is not told': _changed(
        (file) => file.setUint8(_formatAt, 0),
      ),
      'samples of another code': _changed(
        (file) => file.setUint16(_codeAt, 3, Endian.little),
      ),
      'something else before the samples': _changed(
        (file) => file.setUint8(_dataAt, 0),
      ),
      'another rate': _changed(
        (file) => file.setUint32(_hertzAt, 44100, Endian.little),
      ),
      'two channels': _changed(
        (file) => file.setUint16(_channelsAt, 2, Endian.little),
      ),
      'samples of 8 bits': _changed(
        (file) => file.setUint16(_bitsAt, 8, Endian.little),
      ),
    };

    for (final MapEntry(key: name, value: file) in refused.entries) {
      test(name, () {
        expect(() => wavSamples(file), throwsFormatException);
      });
    }
  });
}
