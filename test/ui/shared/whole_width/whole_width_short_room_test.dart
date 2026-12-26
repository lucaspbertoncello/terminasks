import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/pump/pump_themed.dart';

/// Rooms shorter than the name, and how many physical pixels fit in each one.
const List<({double pixelRatio, double room, int pixels})> _rooms = [
  (pixelRatio: 1, room: 80, pixels: 80),
  (pixelRatio: 1, room: 80.7, pixels: 80),
  (pixelRatio: 1.25, room: 80, pixels: 100),
  // 100.375 pixels.
  (pixelRatio: 1.25, room: 80.3, pixels: 100),
  // 100.875 pixels: the nearest whole number does not fit.
  (pixelRatio: 1.25, room: 80.7, pixels: 100),
  (pixelRatio: 1.5, room: 80.3, pixels: 120),
  (pixelRatio: 2, room: 80.4, pixels: 160),
  (pixelRatio: 1.25, room: 0.5, pixels: 0),
];

final Finder _whole = find.byType(WholeWidth);
const Key _neighbor = ValueKey('neighbor');

void main() {
  for (final (:pixelRatio, :room, :pixels) in _rooms) {
    testWidgets('in a room of $room at $pixelRatio, a long name takes the '
        '$pixels whole pixels that fit', (tester) async {
      await _pumpInRoom(tester, room, pixelRatio);

      final width = moreOrLessEquals(pixels / pixelRatio);
      expect(tester.getSize(_whole).width, width);
      expect(tester.getTopLeft(find.byKey(_neighbor)).dx, width);
      final box = tester.renderObject<RenderBox>(_whole);
      expect(box.getDryLayout(BoxConstraints(maxWidth: room)), box.size);
    });
  }

  testWidgets('a room of whole pixels is used to the end', (tester) async {
    // In some of them, the division leaves a hair less than the whole number.
    for (var pixels = 40; pixels <= 80; pixels++) {
      await _pumpInRoom(tester, pixels / 1.75, 1.75);

      expect(
        tester.getSize(_whole).width,
        moreOrLessEquals(pixels / 1.75),
        reason: '$pixels pixels',
      );
    }
  });
}

/// Shows a name that does not fit in [room], with something after it.
Future<void> _pumpInRoom(WidgetTester tester, double room, double pixelRatio) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: room),
            child: WholeWidth(
              child: Text(
                'um nome comprido demais',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TerminalTypography(font: AppFont.geist).small,
              ),
            ),
          ),
          const SizedBox(key: _neighbor, width: 8, height: 20),
        ],
      ),
    ),
    pixelRatio: pixelRatio,
  );
}
