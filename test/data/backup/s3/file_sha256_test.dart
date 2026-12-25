import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/s3/file_sha256.dart';

import '../../../support/backup/sample_copy.dart';

void main() {
  test('a file has the sum of its bytes', () async {
    final file = sampleFile()..writeAsStringSync('Welcome to Amazon S3.');

    // The one that AWS publishes for this text.
    expect(
      '${await fileSha256(file)}',
      '44ce7dd67c959e0d3524ffac1771dfbba87d2b6b4b4e99e42034a8b803f8b072',
    );
  });

  test('a file that is read in many pieces has one sum', () async {
    final file = sampleFile(length: 300000);

    expect(await fileSha256(file), sha256.convert(file.readAsBytesSync()));
  });

  test('a file that is not there is an error of the disk', () async {
    await expectLater(
      fileSha256(newTarget()),
      throwsA(isA<FileSystemException>()),
    );
  });
}
