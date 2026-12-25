import 'package:terminasks/app/sound/sound_device.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// An open output, and when its last sound started.
typedef _Voice = ({SoundDevice device, Duration startedAt});

/// Chooses the output that plays each sound: up to [most] at the same time.
///
/// A sound that cannot play now is never kept for later.
final class SoundVoices {
  /// Creates voices that get their outputs from [open] and read the time,
  /// which only goes forward, in [elapsed].
  SoundVoices({required this._open, required this._elapsed});

  /// How many sounds play at the same time.
  static const int most = 4;

  /// How long nobody tries to open an output after the computer refused.
  static const Duration _retryAfter = Duration(seconds: 5);

  /// How long an output may play. The longest sound has 1.5 s: past this, the
  /// computer will never say that it ended.
  static const Duration _stuckAfter = Duration(seconds: 3);

  /// How long the outputs stay open after the last sound.
  static const Duration _idleAfter = Duration(minutes: 1);

  final SoundDeviceOpener _open;
  final Duration Function() _elapsed;

  /// The open outputs, from the one that started first.
  final List<_Voice> _voices = [];

  Duration _lastStart = Duration.zero;
  Duration? _refusedAt;

  /// Whether some output is open.
  bool get isOpen => _voices.isNotEmpty;

  /// Plays [sound] now, or stays silent when the computer cannot.
  void play(AppSound sound) {
    _closeStuck();
    final device = _takeDevice();
    if (device == null || _start(device, sound)) {
      return;
    }
    // That output may be gone, as when the headphones are pulled out: a new
    // one is that of now.
    final another = _openDevice();
    if (another != null && !_start(another, sound)) {
      _refusedAt = _elapsed();
    }
  }

  /// Closes everything, once nothing has played for 1 minute.
  void closeIdle() {
    _closeStuck();
    if (_elapsed() - _lastStart < _idleAfter) {
      return;
    }
    for (final voice in _voices) {
      voice.device.close();
    }
    _voices.clear();
  }

  void _closeStuck() {
    final now = _elapsed();
    _voices.removeWhere((voice) {
      final isStuck =
          now - voice.startedAt >= _stuckAfter && voice.device.isPlaying;
      if (isStuck) {
        voice.device.close();
      }
      return isStuck;
    });
  }

  /// Takes out of the voices the output for the next sound: one that ended, a
  /// new one or, with all of them playing, the one that started first.
  SoundDevice? _takeDevice() {
    final free = _voices.indexWhere((voice) => !voice.device.isPlaying);
    if (free >= 0) {
      return _voices.removeAt(free).device;
    }
    if (_voices.length < most) {
      return _openDevice();
    }
    return _voices.removeAt(0).device..stop();
  }

  SoundDevice? _openDevice() {
    final refusedAt = _refusedAt;
    if (refusedAt != null && _elapsed() - refusedAt < _retryAfter) {
      return null;
    }
    final device = _open();
    _refusedAt = device == null ? _elapsed() : null;
    return device;
  }

  /// Makes [device] the last voice, or closes it when it refuses [sound].
  bool _start(SoundDevice device, AppSound sound) {
    if (!device.play(sound)) {
      device.close();
      return false;
    }
    _lastStart = _elapsed();
    _voices.add((device: device, startedAt: _lastStart));
    return true;
  }
}
