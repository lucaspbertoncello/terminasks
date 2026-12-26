import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/command/command_text_provider.dart';

void main() {
  late ProviderContainer container;
  late ProviderSubscription<String> line;

  setUp(() {
    container = ProviderContainer.test();
    line = container.listen(commandTextProvider, (_, _) {});
  });

  test('it begins empty, and keeps what is written', () {
    expect(line.read(), isEmpty);

    container.read(commandTextProvider.notifier).write('fonte pl');

    expect(line.read(), 'fonte pl');
  });

  for (final (what, written, completed) in const [
    ('the beginning of a command', 'no', 'nova '),
    ('nothing', '', 'nova '),
    ('the whole name', 'nova ', 'nova '),
    ('no command', 'zz', 'zz'),
    ('two words', 'fonte pl', 'fonte pl'),
  ]) {
    test('completing $what leaves "$completed"', () {
      container.read(commandTextProvider.notifier)
        ..write(written)
        ..complete();

      expect(line.read(), completed);
    });
  }

  test('it is forgotten with the line', () async {
    container.read(commandTextProvider.notifier).write('ajuda');
    expect(line.read(), 'ajuda');

    line.close();
    await container.pump();

    expect(container.read(commandTextProvider), isEmpty);
  });
}
