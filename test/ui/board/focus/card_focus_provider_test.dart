import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';

void main() {
  test('each task has a focus of its own, which goes with the last card '
      'that uses it', () async {
    final container = ProviderContainer.test();
    final used = container.listen(cardFocusProvider('a'), (_, _) {});
    final focus = used.read();
    expect(container.read(cardFocusProvider('a')), same(focus));
    expect(container.read(cardFocusProvider('b')), isNot(same(focus)));

    used.close();
    await container.pump();

    expect(
      () => ChangeNotifier.debugAssertNotDisposed(focus),
      throwsA(anything),
    );
    expect(container.read(cardFocusProvider('a')), isNot(same(focus)));
  });
}
