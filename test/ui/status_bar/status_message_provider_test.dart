import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

void main() {
  testWidgets('has no message at the start', (tester) async {
    final container = ProviderContainer.test();

    expect(container.read(statusMessageProvider), isNull);
  });

  testWidgets('a message is plain and stays for 2,6 s', (tester) async {
    final container = ProviderContainer.test();

    container.read(statusMessageProvider.notifier).show('salvo');

    final message = container.read(statusMessageProvider);
    expect(message?.text, 'salvo');
    expect(message?.kind, StatusMessageKind.info);
    await tester.pump(const Duration(milliseconds: 2599));
    expect(container.read(statusMessageProvider), isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(container.read(statusMessageProvider), isNull);
  });

  testWidgets('a new one takes the place and starts the time again', (
    tester,
  ) async {
    final container = ProviderContainer.test();
    final messages = container.read(statusMessageProvider.notifier)
      ..show('primeira', duration: const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 1500));

    messages.show(
      'segunda',
      kind: StatusMessageKind.failure,
      duration: const Duration(seconds: 2),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    final message = container.read(statusMessageProvider);
    expect(message?.text, 'segunda');
    expect(message?.kind, StatusMessageKind.failure);
    await tester.pump(const Duration(milliseconds: 500));
    expect(container.read(statusMessageProvider), isNull);
  });

  testWidgets('a long one stays for its own time, even after a short one', (
    tester,
  ) async {
    final container = ProviderContainer.test();

    container.read(statusMessageProvider.notifier)
      ..show('passa')
      ..show('fica', duration: const Duration(hours: 1));
    await tester.pump(const Duration(minutes: 59));

    expect(container.read(statusMessageProvider)?.text, 'fica');
    await tester.pump(const Duration(minutes: 1));
    expect(container.read(statusMessageProvider), isNull);
  });

  testWidgets('each one is announced once, as it comes, even with the same '
      'words', (tester) async {
    final container = ProviderContainer.test();
    final messages = container.read(statusMessageProvider.notifier);

    for (final text in ['modo claro', 'modo claro', 'modo escuro']) {
      messages.show(text);

      expect(tester.takeAnnouncements().map((said) => said.message), [text]);
    }

    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeAnnouncements(), isEmpty);
  });

  testWidgets('leaves no timer behind when disposed', (tester) async {
    final container = ProviderContainer.test();
    container.read(statusMessageProvider.notifier).show('salvo');

    // A timer still pending at the end fails the test.
    container.dispose();
  });
}
