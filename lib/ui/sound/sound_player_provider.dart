import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// Plays a sound and does not wait for it. It never throws.
typedef SoundPlayer = void Function(AppSound sound);

/// Who plays the sounds: silent until the startup gives the one of this
/// computer.
final Provider<SoundPlayer> soundPlayerProvider = Provider((ref) => (_) {});
