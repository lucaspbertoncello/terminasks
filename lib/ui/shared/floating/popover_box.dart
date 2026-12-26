import 'package:flutter/painting.dart';
import 'package:terminasks/ui/shared/floating/floating_box.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The box of what opens beside what asked for it, such as a list or the
/// suggestions of the command line.
BoxDecoration popoverBox(TerminalThemeData theme) {
  return floatingBox(
    theme,
    radius: TerminalCorners.panel,
    shadow: browserShadow(
      color: theme.colors.shadow,
      down: 18,
      blur: 40,
      spread: -16,
    ),
  );
}
