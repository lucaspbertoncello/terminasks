import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/command/command_hints.dart';

/// What is written in the command line. It lives while the line is open, so
/// each one begins empty.
final NotifierProvider<CommandTextNotifier, String> commandTextProvider =
    NotifierProvider.autoDispose(CommandTextNotifier.new);

/// Changes the text of the command line.
class CommandTextNotifier extends Notifier<String> {
  @override
  String build() => '';

  /// Takes [text] as what the person wrote.
  void write(String text) => state = text;

  /// Completes the name of the command, as Tab does.
  void complete() => state = completedCommand(state);
}
