import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/filters/category_list_focus_provider.dart';

void main() {
  test('gives one node, let go with the provider', () {
    final container = ProviderContainer.test();
    final node = container.read(categoryListFocusProvider);
    expect(container.read(categoryListFocusProvider), same(node));

    container.dispose();

    expect(
      () => ChangeNotifier.debugAssertNotDisposed(node),
      throwsFlutterError,
    );
  });
}
