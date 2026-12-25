import 'dart:io';

import 'package:terminasks/app/sound/sound_directory.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// Fails when a sound is not where the built app looks for it.
///
/// Usage: `dart tool/ci/check_sounds.dart <executable of the built app>`
void main(List<String> arguments) {
  final [executable] = arguments;
  exitCode = checkSounds(
    operatingSystem: Platform.operatingSystem,
    executable: executable,
    output: stdout,
  );
}

/// Tells [output] whether the app of [executable] has all its sounds, and
/// gives the exit code: 1 when one is missing.
int checkSounds({
  required String operatingSystem,
  required String executable,
  required StringSink output,
}) {
  final missing = missingSounds(
    operatingSystem: operatingSystem,
    executable: executable,
  );
  if (missing.isEmpty) {
    output.writeln('All the ${AppSound.values.length} sounds are there');
    return 0;
  }
  output.writeln('Sounds missing: ${missing.length}\n${missing.join('\n')}');
  return 1;
}

/// The files of the sounds that the app of [executable] would not find.
///
/// Throws an [UnsupportedError] in a system where they are not files.
List<String> missingSounds({
  required String operatingSystem,
  required String executable,
}) {
  final directory = soundDirectory(
    operatingSystem: operatingSystem,
    executable: executable,
  );
  if (directory == null) {
    throw UnsupportedError('No folder of sounds in $operatingSystem.');
  }
  return [
    for (final sound in AppSound.values)
      if (soundFile(directory, sound) case final file
          when !File(file).existsSync())
        file,
  ];
}
