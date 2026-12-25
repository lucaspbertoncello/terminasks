import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/scrollbar_thumb.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scrollbar_painter.dart';
import 'package:terminasks/ui/shared/scroll/whole_pixel_physics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A scrollbar: a block that is dragged, on a rail that goes one screen for
/// each click. The wheel and two fingers scroll over it too.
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
            _scrollTo(_slideFrom - _along(event.pan)),
        child: MouseRegion(
          onHover: (event) =>
              setState(() => _mouseAt = _along(event.localPosition)),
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

  void _press(DragDownDetails details) {
    final at = _along(details.localPosition);
    final thumb = ScrollbarThumb.of(_position);
    if (thumb.holds(at)) {
      setState(() => _grab = (at: at, pixels: _position.pixels));
      return;
    }
    final screen = _position.viewportDimension;
    _scrollTo(_position.pixels + (at < thumb.start ? -screen : screen));
  }

  void _drag(DragUpdateDetails details) {
    if (_grab case (:final at, :final pixels)) {
      final distance = _along(details.localPosition) - at;
      final thumb = ScrollbarThumb.of(_position);
      _scrollTo(pixels + thumb.contentAlong(distance));
    }
  }

  void _letGo() => setState(() => _grab = null);

  void _hearWheel(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      GestureBinding.instance.pointerSignalResolver.register(event, (_) {
        final Offset(:dx, :dy) = event.scrollDelta;
        final isAcross = widget.axis == Axis.horizontal && dx != 0;
        _scrollTo(_position.pixels + (isAcross ? dx : dy));
      });
    }
  }

  void _scrollTo(double target) {
    final metrics = TerminalTheme.of(context).metrics;
    _position.jumpTo(wholeScroll(_position, target, metrics));
  }

  double _along(Offset offset) {
    return widget.axis == Axis.vertical ? offset.dy : offset.dx;
  }
}
