import 'package:flutter/foundation.dart';
import 'package:terminasks/app/motion/windows_motion_setting.dart';

/// Whether the system asks for less motion in a way that Flutter does not tell.
///
/// Only Windows does: [readAnimations] says whether its animations are on, or
/// null when it could not be read, and then the app moves.
bool asksForLessMotion({
  bool? Function() readAnimations = readWindowsAnimations,
}) {
  return defaultTargetPlatform == TargetPlatform.windows &&
      readAnimations() == false;
}
