import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// What scrolls in [pumpScrollArea].
final Finder scrolledContent = find.byKey(_contentKey);

/// The scrollbar of [pumpScrollArea], which has no size when there is none.
final Finder scrollbarOf = find.byKey(const ValueKey('scrollbar'));

/// Where [pumpScrollArea] puts the area, along either axis.
const Rect scrollAreaAt = Rect.fromLTWH(40, 20, 200, 200);

const Key _contentKey = ValueKey('content');

/// Shows an area of 200 x 200 with something [length] long in it, on a screen
/// of 600 x 400, ready to be captured. A [header] stays over it.
Future<void> pumpScrollArea(
  WidgetTester tester, {
  required double length,
  Axis axis = Axis.vertical,
  ScrollController? controller,
  double pixelRatio = 1,
  Widget content = const SizedBox.expand(),
  Widget? header,
  bool keepsBarRoom = false,
}) {
  final isVertical = axis == Axis.vertical;
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(Tone.dark).bg,
        child: Stack(
          children: [
            Positioned.fromRect(
              rect: scrollAreaAt,
              child: TerminalScrollArea(
                axis: axis,
                controller: controller,
                header: header,
                keepsBarRoom: keepsBarRoom,
                child: SizedBox(
                  key: _contentKey,
                  width: isVertical ? null : length,
                  height: isVertical ? length : null,
                  child: content,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    physicalSize: const Size(600, 400) * pixelRatio,
    pixelRatio: pixelRatio,
  );
}
