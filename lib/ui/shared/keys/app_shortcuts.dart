import 'package:flutter/widgets.dart';

/// The shortcuts of the whole app: those of Flutter, but for the arrows.
///
/// On a computer, Flutter gives the focus to what is nearest in the way of an
/// arrow that nobody took, also when something open covers it. As in a browser,
/// such an arrow does nothing here. Who has arrows of its own hears them first.
///
/// With Ctrl, or with Command on a Mac, Flutter scrolls 50 px to the side of the
/// arrow, which no browser does. Page Up and Page Down still scroll.
Map<ShortcutActivator, Intent> appShortcuts() {
  return {
    for (final MapEntry(:key, :value) in WidgetsApp.defaultShortcuts.entries)
      key: switch (value) {
        DirectionalFocusIntent() ||
        ScrollIntent(type: ScrollIncrementType.line) => const DoNothingIntent(),
        _ => value,
      },
  };
}
