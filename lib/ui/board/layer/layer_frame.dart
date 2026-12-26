import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/layer/layer_ground.dart';
import 'package:terminasks/ui/board/layer/layer_transition.dart';

/// What the form, the help and the panels have around their box: the dark
/// ground, the way in and out, and the focus, which hears the keys also with no
/// field focused.
///
/// While it shows, the screen reader finds nothing behind it. On its way out it
/// is only a drawing: it takes no key, no mouse and no focus.
class LayerFrame extends StatelessWidget {
  /// Creates the frame of [child], a box in the middle of the window.
  const LayerFrame({
    required this.arrival,
    required this.way,
    required this.onClose,
    required this.onKey,
    required this.child,
    this.fadesGround = false,
    this.isLeaving = false,
    this.onGone,
    super.key,
  });

  /// The [way] of the help and of the panels.
  static const double panelWay = 8;

  /// How long the box takes to arrive.
  final Duration arrival;

  /// How far below its place the box starts.
  final double way;

  /// What Esc and a click on the ground do.
  final VoidCallback onClose;

  /// Answers the other keys that nobody in the box took.
  final KeyEventResult Function(KeyEvent event) onKey;

  /// The box.
  final Widget child;

  /// Whether the ground takes time to appear and to go away.
  final bool fadesGround;

  /// Whether it is on its way out.
  final bool isLeaving;

  /// Tells that it is not seen anymore.
  final VoidCallback? onGone;

  @override
  Widget build(BuildContext context) {
    return BlockSemantics(
      blocking: !isLeaving,
      child: ExcludeSemantics(
        excluding: isLeaving,
        child: IgnorePointer(
          ignoring: isLeaving,
          child: FocusScope(
            autofocus: true,
            canRequestFocus: !isLeaving,
            onKeyEvent: (_, event) => _hearKey(event),
            child: Stack(
              fit: StackFit.expand,
              children: [
                LayerGround(
                  fades: fadesGround,
                  isLeaving: isLeaving,
                  onPressed: onClose,
                  onGone: onGone,
                ),
                LayerTransition(
                  isLeaving: isLeaving,
                  arrival: arrival,
                  way: way,
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  KeyEventResult _hearKey(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.escape) {
      return onKey(event);
    }
    // Only a new press: a held Esc may have closed a list of the box.
    if (event is KeyDownEvent) {
      onClose();
    }
    // Nor does a repeat go on: a text field would fail to answer it.
    return KeyEventResult.handled;
  }
}
