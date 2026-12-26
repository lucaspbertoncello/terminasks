import 'dart:io';

/// What SQLite puts after the name of a file, for what it may have to undo.
const String journalEnding = '-journal';

/// Where SQLite keeps what it may have to undo in [file]. Without it, a change
/// that was cut in the middle leaves the file broken; beside another file, it
/// breaks that one.
File journalOf(File file) => File('${file.path}$journalEnding');
