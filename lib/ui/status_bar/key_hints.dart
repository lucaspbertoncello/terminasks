import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/status_bar/key_hints_layout.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The keys most used, on the status bar. It fills the room it is given and
/// cuts what does not fit.
///
/// Its right side is on a whole pixel, and its left side is where the exact
/// widths of what comes before it end, which may be inside of one.
///
/// The screen reader skips them: the help has every key.
class KeyHints extends StatelessWidget {
  /// Creates the line of the hints.
  const KeyHints({super.key});

  static const List<KeyHint> _hints = [
    (keys: ['[', ']'], name: 'dia'),
    (keys: ['hjkl'], name: 'navegar'),
    (keys: ['shift', '←→'], name: 'mover'),
    (keys: ['x'], name: 'concluir'),
    (keys: ['enter'], name: 'editar'),
    (keys: ['n'], name: 'nova'),
    (keys: ['/'], name: 'buscar'),
    (keys: ['v'], name: 'ver'),
    (keys: [':'], name: 'comando'),
    (keys: ['?'], name: 'ajuda'),
  ];

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (_, room) => ClipRect(
          clipper: _FromWholePixel(metrics),
          child: _HintLine(_hints, width: room.maxWidth),
        ),
      ),
    );
  }
}

/// Cuts from the whole pixel where the first cap is painted, which may be a
/// fraction to the left of the box.
class _FromWholePixel extends CustomClipper<Rect> {
  const _FromWholePixel(this.metrics);

  final TerminalMetrics metrics;

  @override
  Rect getClip(Size size) {
    final left = size.width + metrics.snap(-size.width);
    return Rect.fromLTRB(left, 0, size.width, size.height);
  }

  @override
  bool shouldReclip(_FromWholePixel oldClipper) {
    return metrics != oldClipper.metrics;
  }
}

/// The hints one after the other, in a line [width] wide.
class _HintLine extends StatelessWidget {
  const _HintLine(this.hints, {required this.width});

  final List<KeyHint> hints;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    // Counted from the right side, which is on a whole pixel.
    final places = placeKeyHints(
      theme.metrics,
      theme.typography,
      hints,
      start: -width,
    );
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        for (final (index, place) in places.indexed)
          Positioned(
            left: width + place.left,
            top: 0,
            bottom: 0,
            width: place.width,
            child: _Hint(hints[index], place, key: ValueKey('hint:$index')),
          ),
      ],
    );
  }
}

/// The caps of a hint and its name, each one in its place.
class _Hint extends StatelessWidget {
  const _Hint(this.hint, this.place, {super.key});

  final KeyHint hint;
  final KeyHintPlace place;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return Stack(
      // The rounding of a width may leave a letter a fraction outside.
      clipBehavior: Clip.none,
      children: [
        for (final (index, left) in place.caps.indexed)
          Positioned(
            left: left,
            child: KeyCap(hint.keys[index], key: ValueKey('key:$index')),
          ),
        Positioned(
          left: place.name,
          child: Text(
            hint.name,
            key: const ValueKey('name'),
            softWrap: false,
            style: theme.typography.small.copyWith(color: theme.colors.fg3),
          ),
        ),
      ],
    );
  }
}
