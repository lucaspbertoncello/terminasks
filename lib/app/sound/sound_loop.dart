import 'dart:async';

import 'package:terminasks/app/sound/sound_voices.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// Plays what is asked, and closes the outputs once they are idle.
///
/// It is what runs inside the isolate of the sounds. While no output is open,
/// it keeps no timer.
final class SoundLoop {
  /// Creates a loop over [voices]. The time of the computer comes from [now].
  SoundLoop({required this._voices, required this._now});

  /// How late a sound may be when it repeats the one before. Past this, the
  /// taps of a held key would all come out together.
  static const Duration _latestRepeat = Duration(milliseconds: 100);

  /// How often the open outputs are checked.
  static const Duration _checkEvery = Duration(seconds: 5);

  final SoundVoices _voices;
  final DateTime Function() _now;

  AppSound? _last;
  Timer? _check;

  /// Plays [sound], asked at [askedAt], unless it repeats the one before and
  /// is late.
  void play(AppSound sound, {required DateTime askedAt}) {
    final isRepeated = sound == _last;
    _last = sound;
    if (isRepeated && _now().difference(askedAt) > _latestRepeat) {
      return;
    }
    _voices.play(sound);
    if (_voices.isOpen) {
      _check ??= Timer.periodic(_checkEvery, (_) => _closeIdle());
    }
  }

  void _closeIdle() {
    _voices.closeIdle();
    if (!_voices.isOpen) {
      _check?.cancel();
      _check = null;
    }
  }
}
