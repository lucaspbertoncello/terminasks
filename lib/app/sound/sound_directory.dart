import 'package:path/path.dart' as p;
import 'package:terminasks/ui/sound/app_sound.dart';

/// Where the sounds are, among the assets of the app.
const String soundAssets = 'assets/sounds';

/// The folder of the sounds in the built app, for the programs of the system
/// that play a file. Null in Windows, which plays from the memory.
///
/// Takes the values of `Platform.operatingSystem` and
/// `Platform.resolvedExecutable`, and does not touch the disk.
String? soundDirectory({
  required String operatingSystem,
  required String executable,
}) {
  final folder = p.posix.dirname(executable);
  return switch (operatingSystem) {
    'linux' => p.posix.join(folder, 'data', 'flutter_assets', soundAssets),
    'macos' => p.posix.join(
      folder,
      '../Frameworks/App.framework/Resources/flutter_assets',
      soundAssets,
    ),
    _ => null,
  };
}

/// The file of [sound] in [directory], the folder of the sounds.
String soundFile(String directory, AppSound sound) {
  return '$directory/${sound.fileName}.wav';
}
