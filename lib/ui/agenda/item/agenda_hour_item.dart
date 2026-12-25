import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/focus/keyboard_focus_builder.dart';
import 'package:terminasks/ui/shared/pressable/tap_inside.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';

/// What the hours of the agenda hold: a block, or the plate of a day that is
/// over. A click opens it and gives it the focus.
///
/// The keyboard reaches it, but Enter and Space are not of its own: in the
/// agenda they are of the task that is selected.
class AgendaHourItem extends StatefulWidget {
  /// Creates the item that [builder] draws.
  const AgendaHourItem({
    required this.semanticLabel,
    required this.tooltip,
    required this.cursor,
    required this.onOpen,
    required this.builder,
    this.onPress,
    this.focusNode,
    super.key,
  });

  /// What the screen reader says.
  final String semanticLabel;

  /// What is said when the mouse stops on it.
  final String tooltip;

  /// The mouse over it.
  final MouseCursor cursor;

  /// Opens the task.
  final VoidCallback onOpen;

  /// Draws it, with what is known of the mouse and of the keyboard.
  final Widget Function(
    BuildContext context, {
    required bool isHovered,
    required bool isFocused,
  })
  builder;

  /// Hears each press and says whether it keeps the focus from coming here.
  final bool Function(PointerDownEvent event)? onPress;

  /// The focus of the item, when somebody else needs to give it.
  final FocusNode? focusNode;

  @override
  State<AgendaHourItem> createState() => _AgendaHourItemState();
}

class _AgendaHourItemState extends State<AgendaHourItem> {
  final FocusNode _ownFocus = FocusNode();
  bool _isHovered = false;

  FocusNode get _focus => widget.focusNode ?? _ownFocus;

  @override
  void dispose() {
    _ownFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Its own group: the keyboard goes through all of it before the next one.
    return FocusTraversalGroup(
      child: TapRegion(
        // As in a browser: a click anywhere else takes the focus away.
        onTapOutside: (_) => _focus.unfocus(),
        child: Semantics(
          container: true,
          label: widget.semanticLabel,
          onTap: widget.onOpen,
          child: Focus(
            focusNode: _focus,
            child: TerminalTooltip(
              text: widget.tooltip,
              child: MouseRegion(
                cursor: widget.cursor,
                onEnter: (_) => setState(() => _isHovered = true),
                onExit: (_) => setState(() => _isHovered = false),
                child: Listener(
                  onPointerDown: _press,
                  child: RawGestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    gestures: {TapGestureRecognizer: tapInside(context, _tap)},
                    child: KeyboardFocusBuilder(
                      focusNode: _focus,
                      builder: (context, {required isShown}) => widget.builder(
                        context,
                        isHovered: _isHovered,
                        isFocused: isShown,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _press(PointerDownEvent event) {
    final isElsewhere = widget.onPress?.call(event) ?? false;
    // A finger may be about to scroll: it takes the focus when it taps.
    if (!isElsewhere && event.kind == PointerDeviceKind.mouse) {
      // What had the focus lets it go in this same event, and would take the
      // request along.
      scheduleMicrotask(_focus.requestFocus);
    }
  }

  void _tap(TapUpDetails details) {
    if (details.kind != PointerDeviceKind.mouse) {
      _focus.requestFocus();
    }
    widget.onOpen();
  }
}
