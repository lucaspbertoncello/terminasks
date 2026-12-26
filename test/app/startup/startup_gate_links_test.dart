import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/links/link_actions_provider.dart';

import '../../support/fakes/fake_link_opener.dart';
import '../../support/pump/pump_gate.dart';

void main() {
  testWidgets('a link goes to who opens them, also after trying again', (
    tester,
  ) async {
    final opener = FakeLinkOpener();
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async => readyStartup(),
      openLink: opener.open,
    );
    await tester.tap(find.text('tentar de novo'));
    await tester.pumpAndSettle();

    await tester
        .container()
        .read(linkActionsProvider)
        .open('https://example.com');

    expect(opener.opened, ['https://example.com']);
  });
}
