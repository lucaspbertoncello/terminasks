import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';

/// Gives the focus back to the card of a task whose form closed.
///
/// The form closes before the board shows what was saved. If that takes the
/// card to another column, the one that had the focus goes away with it, and
/// the new one gets it here. This waits for a single change of the board, and
/// for none once the person presses a key or the mouse.
class EditedCardFocus {
  /// Creates it over the providers of [_ref], waiting for nothing.
  EditedCardFocus(this._ref);

  final WidgetRef _ref;
  ProviderSubscription<Object?>? _board;

  /// Gives the focus to the card of the task [taskId], and again when the board
  /// changes.
  void give(String taskId) {
    stop();
    giveFocus(_ref.read(cardFocusProvider(taskId)));
    _board = _ref.listenManual(boardProvider, (_, _) {
      stop();
      // The new card is on the screen only after the frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => _giveAgain(taskId));
    });
    HardwareKeyboard.instance.addHandler(_hearKey);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_hearPointer);
  }

  /// Waits for the board no more.
  void stop() {
    final board = _board;
    if (board == null) {
      return;
    }
    _board = null;
    board.close();
    HardwareKeyboard.instance.removeHandler(_hearKey);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_hearPointer);
  }

  void _giveAgain(String taskId) {
    final context = _ref.context;
    if (!context.mounted || _ref.read(openLayerProvider) != null) {
      return;
    }
    final card = _ref.read(cardFocusProvider(taskId));
    final frame = FocusScope.of(context, createDependency: false);
    // What the old card let go is still in it until the end of the frame.
    if (card.hasPrimaryFocus || frame.hasPrimaryFocus) {
      giveFocus(card);
    }
  }

  bool _hearKey(KeyEvent event) {
    if (event is KeyDownEvent) {
      stop();
    }
    return false;
  }

  void _hearPointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      stop();
    }
  }
}
