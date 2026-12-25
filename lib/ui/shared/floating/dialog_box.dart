import 'package:flutter/painting.dart';
import 'package:terminasks/ui/shared/floating/floating_box.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

const double _radius = 8;

/// The box of what opens in the middle of the window, such as a form or the
/// help.
BoxDecoration dialogBox(TerminalThemeData theme) {
  return floatingBox(
    theme,
    radius: _radius,
    shadow: browserShadow(
      color: theme.colors.shadow,
      down: 30,
      blur: 60,
      spread: -20,
    ),
  );
}
