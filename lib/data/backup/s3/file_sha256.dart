import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';

/// Works out the SHA-256 of [file], in an isolate and without having it whole
/// in the memory.
Future<Digest> fileSha256(File file) {
  final path = file.path;
  return Isolate.run(() => sha256.bind(File(path).openRead()).first);
}
