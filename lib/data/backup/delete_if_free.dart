import 'dart:io';

/// Deletes [file], if it is there and nobody holds it.
///
/// It is for what is only in the way, and that somebody tries to delete again
/// later.
Future<void> deleteIfFree(File file) async {
  try {
    await file.delete();
  } on FileSystemException {
    // It stays for the next time.
  }
}
