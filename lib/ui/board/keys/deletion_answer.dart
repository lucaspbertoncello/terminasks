import 'package:flutter/services.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';

/// What a key says to the question of whether to delete a task.
enum DeletionAnswer {
  /// To delete it.
  confirm,

  /// To leave it.
  cancel,
}

// Yes in Portuguese and, as in today's app, in English.
const Set<String> _yes = {'s', 'y'};

// They only help the others: a hand on Shift has not answered yet.
final Set<LogicalKeyboardKey> _helpers = {
  LogicalKeyboardKey.shift,
  LogicalKeyboardKey.control,
  LogicalKeyboardKey.alt,
  LogicalKeyboardKey.altGraph,
  LogicalKeyboardKey.meta,
  LogicalKeyboardKey.capsLock,
  LogicalKeyboardKey.numLock,
  LogicalKeyboardKey.scrollLock,
  LogicalKeyboardKey.fn,
};

/// What [event] answers with the [pressed] keys down, or null when it is no
/// answer.
DeletionAnswer? deletionAnswerOf(
  KeyEvent event, {
  required Set<LogicalKeyboardKey> pressed,
}) {
  final key = LogicalKeyboardKey.collapseSynonyms({event.logicalKey});
  if (_helpers.containsAll(key)) {
    return null;
  }
  final isYes =
      _yes.contains(typedCharacter(event, pressed: pressed)) ||
      (isEnter(event) && !hasCommandKey(pressed));
  return isYes ? DeletionAnswer.confirm : DeletionAnswer.cancel;
}
