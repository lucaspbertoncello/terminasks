import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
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
    this.isFocusable = true,
    this.hasInitialFocus = false,
    this.cornerRadius = 3,
    super.key,
  });

  /// What a click, Enter or Space does; null disables the control.
  final VoidCallback? onPressed;

  /// The only name the screen reader says.
  final String semanticLabel;

  /// Draws the control. The states hold [WidgetState.hovered],
  /// [WidgetState.disabled] or nothing.
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  /// Whether what it switches is on; null when it is not a toggle.
  final bool? isToggled;

  /// Whether the keyboard reaches it.
  final bool isFocusable;

  /// Whether it takes the focus when it first appears.
  final bool hasInitialFocus;

  /// The radius of the corners of what [builder] draws, which the focus ring
  /// follows.
  final double cornerRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  // The focus ring of today's app: its thickness and how far it stays.
  static const double _ringWidth = 1.5;
  static const double _ringGap = 2;

  static final Set<LogicalKeyboardKey> _pressKeys = {
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  };

  final FocusNode _focus = FocusNode();
  bool _isHovered = false;

  // The focus is here and the last input was not a finger. A click never brings
  // the focus, so it never brings the ring.
  bool _hasRing = false;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final isEnabled = widget.onPressed != null;
    final ring = _FocusRingPainter(
      color: theme.colors.accent,
      gap: theme.metrics.stroke(_ringGap),
      width: theme.metrics.stroke(_ringWidth),
      cornerRadius: widget.cornerRadius,
    );
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      // Windows reads a button that is also a toggle as a plain button.
      button: widget.isToggled == null,
      toggled: widget.isToggled,
      enabled: isEnabled,
      onTap: widget.onPressed,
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
            onShowFocusHighlight: (isOn) => setState(() => _hasRing = isOn),
            // The hover of FocusableActionDetector goes quiet after a touch, so
            // the mouse is followed here.
            child: MouseRegion(
              cursor: isEnabled
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              onEnter: (_) => setState(() => _isHovered = true),
              onExit: (_) => setState(() => _isHovered = false),
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                gestures: {if (isEnabled) TapGestureRecognizer: _click},
                child: CustomPaint(
                  foregroundPainter: _hasRing ? ring : null,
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
    else if (_isHovered)
      WidgetState.hovered,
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

/// Draws the focus ring outside the box, so that nothing moves.
class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter({
    required this.color,
    required this.gap,
    required this.width,
    required this.cornerRadius,
  });

  final Color color;
  final double gap;
  final double width;
  final double cornerRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final inner = RRect.fromRectAndRadius(
      (Offset.zero & size).inflate(gap),
      Radius.circular(cornerRadius + gap),
    );
    canvas.drawDRRect(inner.inflate(width), inner, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) {
    return color != oldDelegate.color ||
        gap != oldDelegate.gap ||
        width != oldDelegate.width ||
        cornerRadius != oldDelegate.cornerRadius;
  }
}
