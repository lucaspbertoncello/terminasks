import 'dart:async';
import 'dart:io';

import 'package:terminasks/app/sound/sound_directory.dart';
import 'package:terminasks/app/sound/sound_voices.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// The programs that play a file in each system, with their arguments, in the
/// order to try.
const Map<String, List<List<String>>> soundCommands = {
  // paplay works with PulseAudio and with PipeWire.
  'linux': [
    ['paplay'],
    ['pw-play'],
    ['aplay', '-q'],
  ],
  'macos': [
    ['afplay'],
  ],
};

/// A program that started, and the command that started it.
typedef _Begun = ({List<String> command, Process process});

/// Plays each sound with a program of the system, up to [SoundVoices.most] at
/// the same time.
///
/// A sound that cannot play now is never kept for later.
final class CommandSoundPlayer {
  /// Creates a player that tries [commands], each one with its arguments, on
  /// the files of [directory].
  CommandSoundPlayer({
    required List<List<String>> commands,
    required this._directory,
    required this._start,
  }) : _commands = [...commands];

  /// How long a program may run. The longest sound has 1.5 s: past this, it is
  /// waiting for something that does not come.
  static const Duration _longest = Duration(seconds: 5);

  /// The programs that this computer may have. The first has the turn.
  final List<List<String>> _commands;
  final String _directory;
  final Future<Process> Function(String program, List<String> arguments) _start;

  /// The programs that already played a sound: they keep the turn.
  final Set<List<String>> _proven = {};

  int _playing = 0;

  /// Plays [sound] now, or stays silent when the computer cannot.
  void play(AppSound sound) {
    if (_playing == SoundVoices.most) {
      return;
    }
    _playing++;
    unawaited(_play(sound).whenComplete(() => _playing--));
  }

  /// Ends when the program ends, even one that was closed.
  Future<void> _play(AppSound sound) async {
    final begun = await _begin(soundFile(_directory, sound));
    if (begun == null) {
      return;
    }
    final (:command, :process) = begun;
    _letGo(process);
    _judge(command, hasPlayed: await _endsWell(process));
    await process.exitCode;
  }

  /// Starts the program that has the turn on [file], or the next ones while
  /// this computer does not have it. Null when none started.
  Future<_Begun?> _begin(String file) async {
    while (_commands.isNotEmpty) {
      final command = _commands.first;
      try {
        final arguments = [...command.skip(1), file];
        return (
          command: command,
          process: await _start(command.first, arguments),
        );
      } on ProcessException {
        // One that already played is there: only this sound is lost.
        if (_proven.contains(command)) {
          return null;
        }
        _commands.remove(command);
      }
    }
    return null;
  }

  /// Closes the input of [process] and reads its outputs to the end: without
  /// it, Dart keeps what the system lent for them.
  void _letGo(Process process) {
    process.stdin.close().ignore();
    process.stdout.drain<void>().ignore();
    process.stderr.drain<void>().ignore();
  }

  /// Whether [process] ends by itself, and without an error. One that takes
  /// too long is closed, and what it then answers does not count.
  Future<bool> _endsWell(Process process) async {
    try {
      return await process.exitCode.timeout(_longest) == 0;
    } on TimeoutException {
      process.kill();
      return false;
    }
  }

  /// Passes the turn when [command] failed. Of two sounds that fail together,
  /// only the first finds it with the turn.
  void _judge(List<String> command, {required bool hasPlayed}) {
    if (hasPlayed) {
      _proven.add(command);
    } else if (!_proven.contains(command) && _commands.firstOrNull == command) {
      _commands
        ..removeAt(0)
        ..add(command);
    }
  }
}
