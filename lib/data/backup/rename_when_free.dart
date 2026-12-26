import 'dart:io';

/// How long another program may hold the file before it is given up.
const Duration _patience = Duration(seconds: 2);

/// How long to wait before trying again.
const Duration _pause = Duration(milliseconds: 50);

/// What Windows answers while another program holds a file: access denied,
/// sharing violation and lock violation.
const Set<int> _heldCodes = {5, 32, 33};

/// Gives [file] the name [path], in the place of what has it.
///
/// On Windows an antivirus, or another program, may hold a file for an instant:
/// it tries again for two seconds at most, and then throws what the system
/// answered. Any other refusal is thrown at once.
Future<void> renameWhenFree(File file, String path) async {
  final waited = Stopwatch()..start();
  while (true) {
    try {
      await file.rename(path);
      return;
    } on FileSystemException catch (error) {
      if (!isHeldByAnother(error) || waited.elapsed >= _patience) {
        rethrow;
      }
    }
    await Future<void>.delayed(_pause);
  }
}

/// Whether [error] says that another program holds the file.
// On the other systems these numbers mean something else.
bool isHeldByAnother(FileSystemException error) {
  return Platform.isWindows && _heldCodes.contains(error.osError?.errorCode);
}
