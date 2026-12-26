import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/cursor/cursor_walk_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/focus/card_reach_provider.dart';
import 'package:terminasks/ui/board/selection/arriving_card_provider.dart';

/// Gives the focus to the card, or to the block of the agenda, of the task that
/// a command made, once it is on the screen, and shows it whole.
///
/// The screen of the board has one, for all its views.
class ArrivingCardFocus {
  /// Creates it over the providers of [_ref], waiting for nothing.
  ArrivingCardFocus(this._ref);

  final WidgetRef _ref;

  // Whether it already looks when the next frame ends.
  bool _isLooking = false;

  /// Starts to hear which card is waited for.
  void start() {
    _ref.listenManual(arrivingCardProvider, (_, id) {
      if (id != null) {
        _lookAfterFrame();
        // The card may already be there, with nothing else to draw.
        WidgetsBinding.instance.ensureVisualUpdate();
      }
    });
  }

  void _lookAfterFrame() {
    if (!_isLooking) {
      _isLooking = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _look());
    }
  }

  void _look() {
    _isLooking = false;
    if (!_ref.context.mounted) {
      return;
    }
    final id = _ref.read(arrivingCardProvider);
    if (id == null) {
      return;
    }
    // Without a parent the card is not on the screen.
    if (_ref.read(cardFocusProvider(id)).parent == null) {
      // The frame that brings it is asked for by who draws it.
      _lookAfterFrame();
      return;
    }
    _ref.read(arrivingCardProvider.notifier).forget();
    if (_ref.read(cardReachProvider)() == CardReach.focus) {
      _ref.read(cursorWalkProvider).goTo(id);
    }
  }
}
