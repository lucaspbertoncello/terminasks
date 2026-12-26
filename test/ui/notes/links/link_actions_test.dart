import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/links/link_actions.dart';
import 'package:terminasks/ui/notes/links/link_actions_provider.dart';
import 'package:terminasks/ui/notes/links/link_opener_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/fakes/fake_clipboard.dart';
import '../../../support/fakes/fake_link_opener.dart';

const String _address = 'https://www.example.com/a?b=c';

/// The actions over a system that is [opener], and the providers of the app.
(LinkActions, ProviderContainer) _actions(FakeLinkOpener opener) {
  final container = ProviderContainer(
    overrides: [linkOpenerProvider.overrideWithValue(opener.open)],
  );
  addTearDown(container.dispose);
  return (container.read(linkActionsProvider), container);
}

/// Waits for the message to say [text] as [kind], and to leave after [time].
Future<void> _expectMessage(
  WidgetTester tester,
  ProviderContainer container,
  String text,
  StatusMessageKind kind,
  Duration time,
) async {
  final message = container.read(statusMessageProvider);
  expect(message?.text, text);
  expect(message?.kind, kind);
  await tester.pump(time - const Duration(milliseconds: 1));
  expect(container.read(statusMessageProvider), same(message));
  await tester.pump(const Duration(milliseconds: 1));
  expect(container.read(statusMessageProvider), isNull);
}

void main() {
  testWidgets('an address that opens says nothing', (tester) async {
    final opener = FakeLinkOpener();
    final (actions, container) = _actions(opener);

    await actions.open(_address);

    expect(opener.opened, [_address]);
    expect(container.read(statusMessageProvider), isNull);
  });

  testWidgets('one that the system could not open is told', (tester) async {
    final (actions, container) = _actions(FakeLinkOpener()..canOpen = false);

    await actions.open(_address);

    await _expectMessage(
      tester,
      container,
      'não deu para abrir o link',
      StatusMessageKind.failure,
      const Duration(milliseconds: 2600),
    );
  });

  testWidgets('a link that was changed is told', (tester) async {
    final (actions, container) = _actions(FakeLinkOpener());

    actions.tellChanged();

    await _expectMessage(
      tester,
      container,
      'link trocado',
      StatusMessageKind.success,
      const Duration(milliseconds: 1400),
    );
  });

  testWidgets('copying puts the whole address on the clipboard', (
    tester,
  ) async {
    final clipboard = FakeClipboard(tester);
    final (actions, container) = _actions(FakeLinkOpener());

    await actions.copy(_address);

    expect(clipboard.text, _address);
    await _expectMessage(
      tester,
      container,
      'link copiado',
      StatusMessageKind.success,
      const Duration(milliseconds: 1600),
    );
  });

  testWidgets('a clipboard that another program holds is told', (tester) async {
    final clipboard = FakeClipboard(tester, 'antes')..isHeld = true;
    final (actions, container) = _actions(FakeLinkOpener());

    await actions.copy(_address);

    expect(clipboard.text, 'antes');
    await _expectMessage(
      tester,
      container,
      'não deu para copiar o link',
      StatusMessageKind.failure,
      const Duration(milliseconds: 1600),
    );
  });
}
