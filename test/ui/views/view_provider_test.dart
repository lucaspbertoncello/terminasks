import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

void main() {
  test('the app opens on the board', () {
    expect(ProviderContainer.test().read(viewProvider), AppView.board);
  });

  test('the app opens on the view that the startup gives', () {
    final container = ProviderContainer.test(
      overrides: [initialViewProvider.overrideWithValue(AppView.agenda)],
    );

    expect(container.read(viewProvider), AppView.agenda);
  });

  test('show changes the view, and the one on screen tells no one', () {
    final container = ProviderContainer.test();
    final told = <AppView>[];
    container.listen(viewProvider, (_, view) => told.add(view));
    final views = container.read(viewProvider.notifier);

    views
      ..show(AppView.agenda)
      ..show(AppView.agenda)
      ..show(AppView.board);

    expect(told, [AppView.agenda, AppView.board]);
  });
}
