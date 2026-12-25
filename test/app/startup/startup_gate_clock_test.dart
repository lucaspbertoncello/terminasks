import 'package:flutter_test/flutter_test.dart';

import '../../support/pump/pump_gate.dart';

final Finder _clock = find.text('qui 24 dez 14:36');

void main() {
  testWidgets('the app shows the time of the clock it was given', (
    tester,
  ) async {
    await pumpGate(tester, first: readyStartup());

    expect(_clock, findsOneWidget);
  });

  testWidgets('trying again keeps the same clock', (tester) async {
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async => readyStartup(),
    );

    await tester.tap(find.text('tentar de novo'));
    await tester.pumpAndSettle();

    expect(_clock, findsOneWidget);
  });
}
