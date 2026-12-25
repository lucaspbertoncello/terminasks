import 'dart:convert';
import 'dart:typed_data';

/// How many samples a sound of the app has in one second.
const int soundHertz = 48000;

/// How many channels a sound of the app has: one, the same on both sides.
const int soundChannels = 1;

/// The size in bits of each sample of a sound of the app.
const int soundBits = 16;

/// The code of samples that are not compressed, in a WAV file.
const int _uncompressed = 1;

const int _headerLength = 44;

/// The samples of a sound of the app, without the header.
///
/// Any other format is a [FormatException].
Uint8List wavSamples(Uint8List file) {
  if (file.length < _headerLength) {
    throw const FormatException('The header of the sound is not whole');
  }
  final header = ByteData.sublistView(file, 0, _headerLength);
  final length = header.getUint32(40, Endian.little);
  if (!_isOfTheApp(header) || length > file.length - _headerLength) {
    throw const FormatException('This is not a sound of the app');
  }
  return Uint8List.sublistView(file, _headerLength, _headerLength + length);
}

/// Whether [header] is the plain one, of 44 bytes, in the format of the app.
bool _isOfTheApp(ByteData header) {
  String textAt(int start) {
    return latin1.decode(Uint8List.sublistView(header, start, start + 4));
  }

  int numberAt(int start) => header.getUint16(start, Endian.little);

  return textAt(0) == 'RIFF' &&
      textAt(8) == 'WAVE' &&
      textAt(12) == 'fmt ' &&
      numberAt(20) == _uncompressed &&
      numberAt(22) == soundChannels &&
      header.getUint32(24, Endian.little) == soundHertz &&
      numberAt(34) == soundBits &&
      textAt(36) == 'data';
}
