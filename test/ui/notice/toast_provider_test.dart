import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';

List<String> _textsIn(ProviderContainer container) {
  return [for (final toast in container.read(toastProvider)) toast.text];
}

void main() {
  testWidgets('has nothing at the start', (tester) async {
    expect(_textsIn(ProviderContainer.test()), isEmpty);
  });

  testWidgets('two live together, and each leaves 3 s after it came', (
    tester,
  ) async {
    final container = ProviderContainer.test();
    final toasts = container.read(toastProvider.notifier)..show('primeiro');
    await tester.pump(const Duration(seconds: 1));

    toasts.show('segundo');

    expect(_textsIn(container), ['primeiro', 'segundo']);
    await tester.pump(const Duration(milliseconds: 1999));
    expect(_textsIn(container), ['primeiro', 'segundo']);
    await tester.pump(const Duration(milliseconds: 1));
    expect(_textsIn(container), ['segundo']);
    await tester.pump(const Duration(milliseconds: 999));
    expect(_textsIn(container), ['segundo']);
    await tester.pump(const Duration(milliseconds: 1));
    expect(_textsIn(container), isEmpty);
  });

  testWidgets('no two have the same id, even with the same words or after '
      'the others left', (tester) async {
    final container = ProviderContainer.test();
    final toasts = container.read(toastProvider.notifier)
      ..show('igual')
      ..show('igual');
    final ids = [for (final toast in container.read(toastProvider)) toast.id];
    await tester.pump(const Duration(seconds: 3));

    toasts.show('igual');

    ids.add(container.read(toastProvider).single.id);
    expect(ids.toSet(), hasLength(3));
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('each one is announced once, as it comes', (tester) async {
    final container = ProviderContainer.test();
    final toasts = container.read(toastProvider.notifier);

    for (final text in ['primeiro', 'segundo']) {
      toasts.show(text);

      expect(tester.takeAnnouncements().map((said) => said.message), [text]);
    }

    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeAnnouncements(), isEmpty);
  });

  testWidgets('leaves no timer behind when disposed', (tester) async {
    final container = ProviderContainer.test();
    container.read(toastProvider.notifier)
      ..show('primeiro')
      ..show('segundo');

    // A timer still pending at the end fails the test.
    container.dispose();
  });
}
