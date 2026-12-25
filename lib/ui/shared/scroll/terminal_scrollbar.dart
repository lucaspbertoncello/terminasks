import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/scrollbar_thumb.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scrollbar_painter.dart';
import 'package:terminasks/ui/shared/scroll/whole_pixel_physics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A scrollbar: a block that is dragged, on a rail that goes one screen for
/// each click. The wheel and two fingers scroll over it too. As in a browser,
/// it takes the focus from nobody.
///
/// The screen reader does not hear it: it scrolls the content itself.
class TerminalScrollbar extends StatefulWidget {
  /// Creates the bar of what [controller] scrolls along [axis]. It is as long
  /// as what is seen of it.
  const TerminalScrollbar({
    required this.controller,
    required this.axis,
    super.key,
  });

  /// Who scrolls the content.
  final ScrollController controller;

  /// The way in which the content goes.
  final Axis axis;

  @override
  State<TerminalScrollbar> createState() => _TerminalScrollbarState();
}

class _TerminalScrollbarState extends State<TerminalScrollbar> {
  // All but two fingers on a trackpad, which scroll the content instead.
  static const Set<PointerDeviceKind> _draggers = {
    PointerDeviceKind.mouse,
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.unknown,
  };

  double? _mouseAt;

  // Where on the bar the block was taken, and how far the content was. Null
  // when nobody is dragging it.
  ({double at, double pixels})? _grab;

  // How far the content was when two fingers came down.
  double _slideFrom = 0;

  ScrollPosition get _position => widget.controller.position;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Listener(
        onPointerSignal: _hearWheel,
        onPointerPanZoomStart: (_) => _slideFrom = _position.pixels,
        // Not `localPan`, which takes the place of the bar for a distance.
        onPointerPanZoomUpdate: (event) =>
            _wheelTo(_slideFrom - _along(event.pan)),
        child: MouseRegion(
          onEnter: _follow,
          onHover: _follow,
          onExit: (_) => setState(() => _mouseAt = null),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            supportedDevices: _draggers,
            onPanDown: _press,
            onPanUpdate: _drag,
            onPanEnd: (_) => _letGo(),
            onPanCancel: _letGo,
            child: CustomPaint(
              painter: TerminalScrollbarPainter(
                TerminalTheme.of(context),
                controller: widget.controller,
                axis: widget.axis,
                mouseAt: _mouseAt,
                isDragged: _grab != null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _follow(PointerEvent mouse) =>
      setState(() => _mouseAt = _along(mouse.localPosition));

  void _press(DragDownDetails details) {
    _keepFocus();
    final at = _along(details.localPosition);
    final thumb = ScrollbarThumb.of(_position);
    if (thumb.holds(at)) {
      setState(() => _grab = (at: at, pixels: _position.pixels));
      return;
    }
    final screen = _position.viewportDimension;
    _scrollTo(_position.pixels + (at < thumb.start ? -screen : screen));
  }

  /// What has the focus lets it go in this same event, because the press is
  /// outside of it.
  void _keepFocus() {
    final focused = FocusManager.instance.primaryFocus;
    if (focused != null && focused is! FocusScopeNode) {
      scheduleMicrotask(focused.requestFocus);
    }
  }

  void _drag(DragUpdateDetails details) {
    final now = _along(details.localPosition);
    if (_mouseAt != null) {
      // With a button down, a mouse does not hover.
      setState(() => _mouseAt = now);
    }
    if (_grab case (:final at, :final pixels)) {
      final thumb = ScrollbarThumb.of(_position);
      _scrollTo(pixels + thumb.contentAlong(now - at));
    }
  }

  void _letGo() => setState(() => _grab = null);

  void _hearWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) {
      return;
    }
    final target = _position.pixels + _wheelAlong(event);
    // What does not move it may move what is around it.
    if (_wholeAt(target) != _position.pixels) {
      GestureBinding.instance.pointerSignalResolver.register(
        event,
        (_) => _wheelTo(target),
      );
    }
  }

  /// How far [event] goes along the bar. The wheel goes sideways over the one
  /// below, and with Shift, which leaves nothing for the one beside.
  double _wheelAlong(PointerScrollEvent event) {
    final Offset(:dx, :dy) = event.scrollDelta;
    return switch (widget.axis) {
      Axis.horizontal => dx != 0 ? dx : dy,
      Axis.vertical => HardwareKeyboard.instance.isShiftPressed ? dx : dy,
    };
  }

  /// Scrolls as the wheel does over the content, which who is around may hear.
  void _wheelTo(double target) =>
      _position.pointerScroll(_wholeAt(target) - _position.pixels);

  void _scrollTo(double target) => _position.jumpTo(_wholeAt(target));

  double _wholeAt(double target) {
    return wholeScroll(_position, target, TerminalTheme.of(context).metrics);
  }

  double _along(Offset offset) {
    return widget.axis == Axis.vertical ? offset.dy : offset.dx;
  }
}
