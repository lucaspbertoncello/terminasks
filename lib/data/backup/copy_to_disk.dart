import 'dart:io';

/// Writes in [target] what [source] has, and waits until it is on the disk, and
/// not only in the memory of the system.
///
/// Not with [File.copy]: on Windows it goes through a file with a name that
/// nobody knows, and a power cut would leave that one there for ever.
Future<void> copyToDisk(File source, File target) async {
  final written = await target.open(mode: FileMode.write);
  try {
    await for (final piece in source.openRead()) {
      await written.writeFrom(piece);
    }
    await written.flush();
  } finally {
    await written.close();
  }
}
