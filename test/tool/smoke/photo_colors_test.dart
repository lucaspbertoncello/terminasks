import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import '../../support/backup/data_folder.dart';
import '../../support/smoke/run_python.dart';

const int _width = 3;
const int _height = 9;

/// A photo of [_width] x [_height] with a bar of 2 rows at the top and another
/// at the foot, `#262624`, around a ground of `#1F1E1D`.
///
/// Its rows go from the foot to the top, or the other way when [isTopDown].
Uint8List _photo({required int bytesPerPixel, bool isTopDown = false}) {
  final rowSize = (_width * bytesPerPixel + 3) ~/ 4 * 4;
  const headers = 54;
  final photo = Uint8List(headers + rowSize * _height);
  photo.setAll(0, 'BM'.codeUnits);
  ByteData.sublistView(photo)
    ..setUint32(10, headers, Endian.little)
    ..setUint32(14, 40, Endian.little)
    ..setInt32(18, _width, Endian.little)
    ..setInt32(22, isTopDown ? -_height : _height, Endian.little)
    ..setUint16(26, 1, Endian.little)
    ..setUint16(28, bytesPerPixel * 8, Endian.little);
  for (var y = 2; y < _height - 2; y++) {
    photo.setAll(headers + y * rowSize + bytesPerPixel, [0x1D, 0x1E, 0x1F]);
  }
  for (final y in [0, 1, _height - 2, _height - 1]) {
    photo.setAll(headers + y * rowSize + bytesPerPixel, [0x24, 0x26, 0x26]);
  }
  // Only the last row of the file, to tell its two ends apart.
  photo.setAll(headers + (_height - 2) * rowSize + bytesPerPixel, [3, 2, 1]);
  return photo;
}

String _colorsOf(Uint8List photo) {
  final file = File('${newDataFolder().path}/photo.bmp')
    ..writeAsBytesSync(photo);
  final done = runPython(['tool/smoke/photo_colors.py', file.path, '1', '1']);
  expect(done.code, 0, reason: done.error);
  return done.said;
}

void main() {
  for (final bytesPerPixel in [3, 4]) {
    test('reads the three colors of a photo of $bytesPerPixel bytes', () {
      expect(
        _colorsOf(_photo(bytesPerPixel: bytesPerPixel)),
        '#010203 #1F1E1D #262624',
      );
    });
  }

  test('reads a photo that goes from the top to the foot', () {
    expect(
      _colorsOf(_photo(bytesPerPixel: 4, isTopDown: true)),
      '#262624 #1F1E1D #010203',
    );
  });
}
