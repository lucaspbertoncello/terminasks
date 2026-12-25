import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';
import 'pump_look.dart';
import 'today_look.dart';

void main() {
  testWidgets('the panel of an open list is in the photo', (tester) async {
    await pumpLook(
      tester,
      TodayLook.read('boardSmallest'),
      Popover(
        isOpen: true,
        onClose: (_) {},
        builder: (_) => const SizedBox(width: 90, height: 40),
        child: const SizedBox(width: 60, height: 20),
      ),
      at: const Rect.fromLTWH(100, 50, 60, 20),
      tone: Tone.dark,
    );
    await tester.pumpAndSettle();

    // The box of the owner ends at 70, and the list starts 4 px below.
    expect(
      (await capturePixels(tester)).at(150, 90),
      clayPalette(Tone.dark).bg1,
    );
  });
}
