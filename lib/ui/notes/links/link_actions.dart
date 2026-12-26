import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/links/link_opener_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// What is done with a link of a note, wherever it was asked. The status bar
/// tells what the person would not see.
class LinkActions {
  /// Creates the actions over the providers of the app.
  const LinkActions(this._ref);

  static const Duration _openTime = Duration(milliseconds: 2600);
  static const Duration _copyTime = Duration(milliseconds: 1600);
  static const Duration _changeTime = Duration(milliseconds: 1400);

  final Ref _ref;

  /// Opens [address] out of the app, which is heard before the system answers.
  Future<void> open(String address) async {
    _ref.read(playSoundProvider)(AppSound.navigate);
    final isOpen = await _ref.read(linkOpenerProvider)(address);
    if (!isOpen) {
      _tell('não deu para abrir o link', StatusMessageKind.failure, _openTime);
    }
  }

  /// Puts the whole [address] on the clipboard.
  Future<void> copy(String address) async {
    try {
      await Clipboard.setData(ClipboardData(text: address));
    } on PlatformException {
      // Another program may be holding the clipboard.
      _tell('não deu para copiar o link', StatusMessageKind.failure, _copyTime);
      return;
    }
    _tell('link copiado', StatusMessageKind.success, _copyTime);
    if (_ref.mounted) {
      _ref.read(playSoundProvider)(AppSound.save);
    }
  }

  /// Tells that a link of a text got another address, which is heard.
  void tellChanged() {
    _tell('link trocado', StatusMessageKind.success, _changeTime);
    _ref.read(playSoundProvider)(AppSound.save);
  }

  void _tell(String text, StatusMessageKind kind, Duration duration) {
    // The system may answer after the app closed.
    if (_ref.mounted) {
      _ref
          .read(statusMessageProvider.notifier)
          .show(text, kind: kind, duration: duration);
    }
  }
}
