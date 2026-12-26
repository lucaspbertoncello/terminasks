import 'package:flutter/widgets.dart';

/// The shortcuts of the whole app: those of Flutter, but for the arrows.
///
/// On a computer, Flutter gives the focus to what is nearest in the way of an
/// arrow that nobody took, also when something open covers it. As in a browser,
/// such an arrow does nothing here. Who has arrows of its own hears them first.
Map<ShortcutActivator, Intent> appShortcuts() {
  return {
    for (final MapEntry(:key, :value) in WidgetsApp.defaultShortcuts.entries)
      key: value is DirectionalFocusIntent ? const DoNothingIntent() : value,
  };
}
