import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/item/agenda_spot_of.dart';
import 'package:terminasks/ui/agenda/reveal_in_agenda.dart';
import 'package:terminasks/ui/board/focus/card_focus_node.dart';

/// Hears the focus come to the items of the agenda, and to their boxes.
///
/// An item asked for quietly is only getting its focus back, or is where the
/// cursor goes: who asked for it selects it and shows it, if that is the case.
class AgendaReach {
  /// Starts to hear.
  AgendaReach({required this.onArrive, required this.onReach}) {
    FocusManager.instance.addListener(_hear);
  }

  /// The focus came to an item, in any way.
  final VoidCallback onArrive;

  /// The person took the focus to the item of the task with an id, which is
  /// shown whole at once when it was with the keyboard.
  final void Function(String id) onReach;

  // Who had the focus last. While the window does not have the keyboard, Flutter
  // keeps it with the root, and then gives it back as if it were asked for.
  FocusNode? _last;

  /// Stops hearing.
  void dispose() => FocusManager.instance.removeListener(_hear);

  void _hear() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == FocusManager.instance.rootScope) {
      return;
    }
    final isBack = focus == _last;
    _last = focus;
    final spot = agendaSpotOf(focus);
    if (focus == null || spot == null || isBack) {
      return;
    }
    onArrive();
    if (focus is CardFocusNode && focus.isQuiet) {
      return;
    }
    onReach(spot.task.id);
    // The mouse is already on what it gives the focus to.
    final mode = FocusManager.instance.highlightMode;
    if (mode == FocusHighlightMode.traditional) {
      // On its own, Flutter shows only the box, or leaves it below the header.
      revealInAgenda(focus, isAtOnce: true);
    }
  }
}
