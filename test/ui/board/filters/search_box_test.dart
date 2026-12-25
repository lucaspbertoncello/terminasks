import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/field_box/field_box.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_filter_bar.dart';

void main() {
  testWidgets('the box of the search has corners of 6 and, at rest, a border '
      'in line', (tester) async {
    await pumpFilterBar(tester);

    final box = tester.widget<FieldBox>(
      find.descendant(
        of: filterPart('search'),
        matching: find.byType(FieldBox),
      ),
    );

    expect(box.radius, 6);
    expect(box.borderColor, clayPalette(Tone.dark).line);
    expect(box.isFocused, isFalse);
  }, variant: onWindows);
}
