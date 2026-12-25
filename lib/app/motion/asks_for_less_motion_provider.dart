import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Asks the system, at each call, whether it wants less motion.
///
/// The startup gives it, so that no test depends on the computer it runs on.
final Provider<bool Function()> asksForLessMotionProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives the system.'),
);
