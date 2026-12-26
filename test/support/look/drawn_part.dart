import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import 'look_part.dart';
import 'today_look.dart';

/// The part [path] of [look] drawn by hand from its own numbers, to test what
/// compares the screen with them. Whatever else is given is a change to it.
class DrawnPart extends StatelessWidget {
  /// Draws [path] as in today's app, in [tone].
  const DrawnPart(
    this.look,
    this.path, {
    this.tone = Tone.dark,
    this.text,
    this.fontSize,
    this.weight,
    this.ink,
    this.isStruck,
    this.ground,
    this.border,
    this.extraSize = Offset.zero,
    this.lettersDown = 0,
    this.inside = const [],
    super.key,
  });

  /// Where the numbers come from.
  final TodayLook look;

  /// The name of the part.
  final String path;

  /// Which of its colors are used.
  final Tone tone;

  /// What is written in place of its own text.
  final String? text;

  /// The size of its letters.
  final double? fontSize;

  /// The weight of its letters.
  final FontWeight? weight;

  /// The color of its letters.
  final Color? ink;

  /// Whether a line crosses its text.
  final bool? isStruck;

  /// The color behind it.
  final Color? ground;

  /// The color around it.
  final Color? border;

  /// How much wider and higher it is.
  final Offset extraSize;

  /// How much lower its letters stand.
  final double lettersDown;

  /// The parts drawn inside it, each one in its place.
  final List<DrawnPart> inside;

  LookPart get _part {
    return look.parts[path] ?? (throw ArgumentError.value(path, 'path'));
  }

  /// The rectangle that Chrome paints, with every side on a whole pixel.
  Rect get _place {
    final Rect(:left, :top, :right, :bottom) = _part.rect;
    return Rect.fromLTRB(
      left.roundToDouble(),
      top.roundToDouble(),
      right.roundToDouble(),
      bottom.roundToDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final place = _place;
    final ground = this.ground ?? _probe('ground');
    final border = this.border ?? _probe('top');
    return SizedBox(
      key: ValueKey(path.split('/').last),
      width: place.width + extraSize.dx,
      height: place.height + extraSize.dy,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ground,
          border: border == null ? null : Border.all(color: border),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Away from the left side, where the color behind it is looked at.
            Positioned(
              left: 6,
              child: _standing(
                Text(text ?? _part.own ?? _part.text ?? '', style: _style),
              ),
            ),
            for (final child in inside)
              Positioned(
                left: child._place.left - place.left,
                top: child._place.top - place.top,
                child: child,
              ),
          ],
        ),
      ),
    );
  }

  /// Puts [letters] on the row where they stand today.
  Widget _standing(Widget letters) {
    final baseline = _part.baseline;
    return baseline == null
        ? letters
        : Baseline(
            baseline: baseline - _place.top + lettersDown,
            baselineType: TextBaseline.alphabetic,
            child: letters,
          );
  }

  TextStyle get _style {
    final part = _part;
    final weight = part.weight;
    return TerminalTypography(font: AppFont.geist).body.copyWith(
      fontSize: fontSize ?? part.size,
      fontWeight: this.weight ?? (weight == null ? null : FontWeight(weight)),
      color: ink ?? part.inkIn(tone),
      decoration: isStruck ?? part.isStruck ? TextDecoration.lineThrough : null,
    );
  }

  Color? _probe(String side) {
    final probe = _part.probes.where((probe) => probe.side == side).firstOrNull;
    return tone == Tone.dark ? probe?.dark : probe?.light;
  }
}
