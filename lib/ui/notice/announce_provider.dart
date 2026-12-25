import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tells the screen reader what changed on screen.
///
/// A live region says nothing on the desktop: whoever changes the screen calls
/// this, once, and what draws the change does not.
final Provider<void Function(String text)> announceProvider = Provider(
  (ref) => _announce,
);

void _announce(String text) {
  // The app has only one window.
  final view = WidgetsBinding.instance.platformDispatcher.implicitView;
  if (view != null) {
    unawaited(SemanticsService.sendAnnouncement(view, text, TextDirection.ltr));
  }
}
