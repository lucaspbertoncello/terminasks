import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/keys/board_command.dart';
import 'package:terminasks/ui/board/keys/board_command_of.dart';
import 'package:terminasks/ui/board/keys/board_key_actions_provider.dart';
import 'package:terminasks/ui/board/keys/deletion_answer.dart';
import 'package:terminasks/ui/board/keys/task_deletion_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/is_window_covered_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_focus_provider.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/shared/keys/is_on_button.dart';
import 'package:terminasks/ui/shared/keys/is_writing.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';
import 'package:terminasks/ui/shell/dragging_provider.dart';
import 'package:terminasks/ui/shell/window_focus.dart';
import 'package:terminasks/ui/views/view_provider.dart';

/// Gives the keys to the board, or to the question of whether to delete a task
/// while it is open. A text field, a button and what is open over the board
/// have their own keys first, and the panel of the notes all of them while the
/// focus is in it.
///
/// It takes the focus when it appears, so the keys work with no click before,
/// and gets it back when what is inside lets it go, or left while the window was
/// without the keyboard.
class ShellKeys extends ConsumerStatefulWidget {
  /// Creates the keys around [child].
  const ShellKeys({required this.child, super.key});

  /// The whole app.
  final Widget child;

  @override
  ConsumerState<ShellKeys> createState() => _ShellKeysState();
}

class _ShellKeysState extends ConsumerState<ShellKeys> {
  // The keys that are down and what each one asked for. With null, its repeats
  // are for nobody: `n` held to open the form would write in the title.
  final Map<LogicalKeyboardKey, BoardCommand?> _held = {};

  final WindowFocus _windowFocus = WindowFocus();

  Set<LogicalKeyboardKey> get _pressed =>
      HardwareKeyboard.instance.logicalKeysPressed;

  @override
  void initState() {
    super.initState();
    // Also the keys that a button or a layer took.
    ref.listenManual(openLayerProvider, (_, _) {
      for (final key in _pressed) {
        _held[key] = null;
      }
    });
    _windowFocus.start();
  }

  @override
  void dispose() {
    _windowFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      autofocus: true,
      onKeyEvent: (_, event) => _hear(event),
      child: widget.child,
    );
  }

  KeyEventResult _hear(KeyEvent event) {
    if (event is! KeyUpEvent && _isOfNobody(event)) {
      _held[event.logicalKey] = null;
      return KeyEventResult.handled;
    }
    if (event is KeyRepeatEvent) {
      return _repeat(event.logicalKey);
    }
    _held.remove(event.logicalKey);
    if (event is! KeyDownEvent || !_isListening() || _isOfButton(event)) {
      return KeyEventResult.ignored;
    }
    return switch (ref.read(openLayerProvider)) {
      DeleteQuestionLayer(:final task) => _answer(task, event),
      _ => _press(event),
    };
  }

  KeyEventResult _press(KeyDownEvent event) {
    final command = _commandOf(event);
    if (command == null || !_isBoardListening()) {
      return KeyEventResult.ignored;
    }
    _held[event.logicalKey] = command;
    ref.read(boardKeyActionsProvider).run(command);
    return KeyEventResult.handled;
  }

  KeyEventResult _repeat(LogicalKeyboardKey key) {
    if (!_held.containsKey(key)) {
      return KeyEventResult.ignored;
    }
    final command = _held[key];
    if (command != null && command.mayRepeat && _isBoardListening()) {
      ref.read(boardKeyActionsProvider).run(command);
    }
    return KeyEventResult.handled;
  }

  KeyEventResult _answer(Task task, KeyDownEvent event) {
    final deletion = ref.read(taskDeletionProvider);
    switch (deletionAnswerOf(event, pressed: _pressed)) {
      case null:
        return KeyEventResult.ignored;
      case DeletionAnswer.confirm:
        unawaited(deletion.confirm(task));
      case DeletionAnswer.cancel:
        deletion.cancel();
    }
    // A shortcut is also for who it is for: Alt+F4 closes the window.
    return hasCommandKey(_pressed)
        ? KeyEventResult.ignored
        : KeyEventResult.handled;
  }

  /// What [event] asks of the view on screen, or null.
  BoardCommand? _commandOf(KeyEvent event) {
    return boardCommandOf(
      event,
      pressed: _pressed,
      view: ref.read(viewProvider),
    );
  }

  /// Whether [event] is kept from everybody because the screen is busy. What the
  /// board does not take, Flutter does: Tab would take the focus, and the
  /// selection with it, to another card. With a layer over all the window the
  /// keys are of the layer.
  bool _isOfNobody(KeyEvent event) {
    if (!_isBusy() || isWriting() || ref.read(isWindowCoveredProvider)) {
      return false;
    }
    final isTab =
        event.logicalKey == LogicalKeyboardKey.tab && !hasCommandKey(_pressed);
    return isTab || _commandOf(event) != null;
  }

  /// Whether something is dragged, or the day turns on the screen.
  bool _isBusy() => ref.read(draggingProvider) || ref.read(dayTurningProvider);

  /// Whether the keys do anything now, the answer to the question included. All
  /// that silences every one of them is here.
  bool _isListening() {
    return !isWriting() &&
        !_isBusy() &&
        !ref.read(notesPanelFocusProvider).hasFocus;
  }

  /// Whether the keys are of the board now, and not of what is open over it.
  bool _isBoardListening() {
    return _isListening() && ref.read(openLayerProvider) == null;
  }

  /// Whether [event] presses the button that has the focus.
  bool _isOfButton(KeyEvent event) {
    final isPress =
        isEnter(event) || event.logicalKey == LogicalKeyboardKey.space;
    return isPress && isOnButton();
  }
}
