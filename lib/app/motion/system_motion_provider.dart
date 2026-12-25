import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/app/motion/asks_for_less_motion_provider.dart';

/// Whether the system asks for less motion, beside what the `MediaQuery` says.
///
/// Read at the start and each time the app comes back: the person changes it in
/// another window.
final Provider<bool> systemMotionProvider = Provider((ref) {
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(lifecycle.dispose);
  return ref.watch(asksForLessMotionProvider)();
});
