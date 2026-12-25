import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/day_name/day_name.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  testWidgets('the name and its star are written together', (tester) async {
    await _pump(tester, name: 'qui', isStarred: true);

    expect(find.text('qui*'), findsOneWidget);
    expect(styleOf(tester, 'qui*')!.color, clayPalette(Tone.dark).fg2);
  });

  testWidgets('without a name, only the star is left', (tester) async {
    await _pump(tester, name: '', isStarred: true);

    expect(find.text('*'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required String name,
  required bool isStarred,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: DayName(
        name: name,
        isStarred: isStarred,
        isOpen: false,
        isLit: false,
      ),
    ),
  );
}
