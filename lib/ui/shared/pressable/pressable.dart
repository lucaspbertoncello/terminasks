import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/focus/focus_ring_painter.dart';
import 'package:terminasks/ui/shared/pressable/pressable_semantics.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The base of everything that is pressed: buttons, tabs, cards and options.
///
/// It takes care of the mouse, the keyboard, the focus ring and the screen
/// reader, and decides no color and no shape: [builder] draws from the states.
class Pressable extends StatefulWidget {
  /// Creates a control that draws what [builder] returns.
  const Pressable({
    required this.onPressed,
    required this.semanticLabel,
    required this.builder,
    this.isToggled,
    this.isExpanded,
    this.isChosen,
    this.disabledCursor = SystemMouseCursors.basic,
    this.isFocusable = true,
    this.hasInitialFocus = false,
    this.hasFocusRing = true,
    this.focusNode,
    this.cornerRadius = TerminalCorners.block,
    super.key,
  });

  /// What a click, Enter or Space does; null disables the control.
  final VoidCallback? onPressed;

  /// The only name the screen reader says.
  final String semanticLabel;

  /// Draws the control. The states hold [WidgetState.disabled] alone, or
  /// [WidgetState.hovered] and [WidgetState.focused], each one when it is so.
  /// The focus counts only when it came from a key.
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  /// Whether what it switches is on; null when it is not a toggle.
  final bool? isToggled;

  /// Whether what it opens is open; null when it opens nothing.
  final bool? isExpanded;

  /// Whether it is the chosen one of a group in which only one is on; null when
  /// it is not one of such a group. With it, the screen reader hears that, and
  /// not a button.
  final bool? isChosen;

  /// What the mouse shows over it while it is disabled.
  final MouseCursor disabledCursor;

  /// Whether the keyboard reaches it.
  final bool isFocusable;

  /// Whether it takes the focus when it first appears.
  final bool hasInitialFocus;

  /// Whether the ring is drawn around it when the focus comes from a key.
  /// Without it, [builder] shows where the focus is.
  final bool hasFocusRing;

  /// The focus of the control, when somebody else needs to give it.
  final FocusNode? focusNode;

  /// The radius of the corners of what [builder] draws, which the focus ring
  /// follows.
  final double cornerRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  static final Set<LogicalKeyboardKey> _pressKeys = {
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  };

  final FocusNode _ownFocus = FocusNode();
  bool _isHovered = false;

  // The focus is here and the last input was a key.
  bool _isFocusShown = false;

  FocusNode get _focus => widget.focusNode ?? _ownFocus;

  @override
  void dispose() {
    _ownFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;
    final theme = TerminalTheme.of(context);
    final ring = _isFocusShown && widget.hasFocusRing
        ? FocusRingPainter(theme, cornerRadius: widget.cornerRadius)
        : null;
    return PressableSemantics(
      label: widget.semanticLabel,
      onTap: widget.onPressed,
      isToggled: widget.isToggled,
      isExpanded: widget.isExpanded,
      isChosen: widget.isChosen,
      child: TapRegion(
        // As in a browser: a click anywhere else takes the focus away.
        onTapOutside: (_) => _focus.unfocus(),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _stopRepeats,
          child: FocusableActionDetector(
            focusNode: _focus,
            enabled: isEnabled && widget.isFocusable,
            autofocus: widget.hasInitialFocus,
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) => widget.onPressed?.call(),
              ),
            },
            onShowFocusHighlight: (isOn) =>
                setState(() => _isFocusShown = isOn),
            // The hover of FocusableActionDetector goes quiet after a touch, so
            // the mouse is followed here.
            child: MouseRegion(
              cursor: isEnabled
                  ? SystemMouseCursors.click
                  : widget.disabledCursor,
              onEnter: (_) => setState(() => _isHovered = true),
              onExit: (_) => setState(() => _isHovered = false),
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                gestures: {if (isEnabled) TapGestureRecognizer: _click},
                child: CustomPaint(
                  foregroundPainter: ring,
                  child: ExcludeSemantics(
                    child: widget.builder(context, _states),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Set<WidgetState> get _states => {
    if (widget.onPressed == null)
      WidgetState.disabled
    else ...{
      if (_isHovered) WidgetState.hovered,
      if (_isFocusShown) WidgetState.focused,
    },
  };

  /// A tap that no distance cancels: a GestureDetector gives up after 18 px.
  GestureRecognizerFactory get _click =>
      GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
        () => TapGestureRecognizer(
          preAcceptSlopTolerance: null,
          postAcceptSlopTolerance: null,
        ),
        (tap) => tap.onTapUp = _pressIfInside,
      );

  void _pressIfInside(TapUpDetails details) {
    final box = context.findRenderObject();
    // Where the box is now: it may have moved since the mouse went down.
    if (box is RenderBox &&
        box.size.contains(box.globalToLocal(details.globalPosition))) {
      widget.onPressed?.call();
    }
  }

  /// Takes the repeats of a held key. One that is only ignored goes up to the
  /// shortcuts of the WidgetsApp, which press again.
  KeyEventResult _stopRepeats(FocusNode node, KeyEvent event) =>
      event is KeyRepeatEvent && _pressKeys.contains(event.logicalKey)
      ? KeyEventResult.handled
      : KeyEventResult.ignored;
}
