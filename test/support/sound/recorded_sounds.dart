import 'package:terminasks/ui/sound/app_sound.dart';

/// A player that only writes down what it is asked for.
final class RecordedSounds {
  final List<AppSound> _asked = [];

  /// What it was asked for, in order.
  List<AppSound> get asked => List.unmodifiable(_asked);

  /// Forgets what it was asked for.
  void clear() => _asked.clear();

  /// Writes down [sound].
  void play(AppSound sound) => _asked.add(sound);
}
