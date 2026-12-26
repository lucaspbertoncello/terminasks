import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/text_areas/area_pieces.dart';
import 'package:terminasks/ui/shared/text_areas/text_area.dart';
import 'package:terminasks/ui/shared/text_areas/text_with_areas.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// The ground of [pumpTextAreas].
const Color areasGround = Color(0xFFFFFFFF);

/// The ground of what the mouse is on in [pressedArea].
const Color litArea = Color(0xFFFF0000);

/// The style of the text of [pumpTextAreas]: black letters of 9 px, on lines of
/// 24.
TextStyle areasStyle([AppFont font = AppFont.geist]) =>
    TerminalTypography(font: font).body
        .copyWith(color: const Color(0xFF000000));

/// The text of [pumpTextAreas].
final Finder textWithAreas = find.byType(TextWithAreas);

/// An area from [start] to [end], named [name], that is pressed on its pieces.
/// It writes down in [seen] its pieces, and in [lit] its name while the mouse is
/// on it.
TextArea pressedArea(
  int start,
  int end, {
  String name = 'area',
  VoidCallback? onPressed,
  List<ValueListenable<List<Rect>>>? seen,
  Set<String>? lit,
  EdgeInsets reach = EdgeInsets.zero,
  bool takesLine = false,
}) {
  return TextArea(
    start: start,
    end: end,
    reach: reach,
    takesLine: takesLine,
    builder: (_, pieces) {
      seen?.add(pieces);
      return Pressable(
        onPressed: onPressed ?? _ignore,
        semanticLabel: name,
        isInside: (local) => isOnPieces(pieces.value, local),
        builder: (_, states) {
          final isLit = states.contains(WidgetState.hovered);
          isLit ? lit?.add(name) : lit?.remove(name);
          return ColoredBox(color: isLit ? litArea : areasGround);
        },
      );
    },
  );
}

/// Shows [text] with [areas] at the corner of the screen, in a room [width]
/// wide with [sides], ready to be captured. Its style is the one of
/// [areasStyle], in [font].
Future<void> pumpTextAreas(
  WidgetTester tester,
  List<InlineSpan> text, {
  List<TextArea> areas = const [],
  double width = 90,
  double sides = 0,
  double pixelRatio = 1,
  AppFont font = AppFont.geist,
}) {
  final style = areasStyle(font);
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: areasGround,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: TextWithAreas(
              TextSpan(style: style, children: text),
              areas: areas,
              sides: sides,
              strut: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
            ),
          ),
        ),
      ),
    ),
    font: font,
    physicalSize: const Size(300, 200) * pixelRatio,
    pixelRatio: pixelRatio,
  );
}

void _ignore() {}
