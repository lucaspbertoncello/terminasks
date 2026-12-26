import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the sound is on when the app opens: it is, unless the startup says
/// that it was left off.
final Provider<bool> initialSoundOnProvider = Provider((ref) => true);
