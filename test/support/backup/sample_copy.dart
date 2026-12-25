import 'dart:io';

import 'package:terminasks/domain/backup/backup_copy.dart';

import 'copy_named.dart';
import 'data_folder.dart';

/// The copy that the tests of the bucket send and fetch.
final BackupCopy sampleCopy = copyNamed('2026-12-24-081200.sqlite');

/// Where S3 has [sampleCopy].
const String sampleKey = 'terminasks/2026-12-24-081200.sqlite';

/// A file with [length] bytes that do not repeat every 256.
File sampleFile({int length = 1000}) {
  return File('${newDataFolder().path}/copy.sqlite')
    ..writeAsBytesSync([for (var i = 0; i < length; i++) i % 251]);
}

/// Where a copy that comes from the bucket goes. There is nothing there yet.
File newTarget() => File('${newDataFolder().path}/fetched.sqlite');
