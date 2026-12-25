import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

/// The middle of each side of the ring of the title, which goes past the chip
/// above and below.
const List<Offset> _ringOfTitle = [
  Offset(140, 38),
  Offset(140, 69),
  Offset(67, 54),
  Offset(333, 54),
];

Future<List<Color>> _seen(WidgetTester tester) async {
  await tester.pumpAndSettle();
  final photo = await capturePixels(tester);
  return [
    for (final at in _ringOfTitle) photo.at(at.dx.round(), at.dy.round()),
  ];
}

void main() {
  final colors = clayPalette(Tone.dark);

  testWidgets('Tab from the box to the title of a selected chip shows the '
      'ring around the title, whole', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpAgendaItem(
      tester,
      sampleChip(isSelected: true, focusNode: focus),
      size: const Size(300, 28),
    );
    expect(await _seen(tester), everyElement(isNot(colors.accent)));

    await pressTab(tester);
    await pressTab(tester);

    expect(focus.hasPrimaryFocus, isTrue);
    expect(await _seen(tester), everyElement(colors.accent));
  });
}
