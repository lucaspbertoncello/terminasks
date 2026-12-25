import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';

void main() {
  testWidgets('tells the screen reader of the window', (tester) async {
    final container = ProviderContainer.test();

    container.read(announceProvider)('Regar as plantas: Fazendo.');

    final said = tester.takeAnnouncements().single;
    expect(said.message, 'Regar as plantas: Fazendo.');
    expect(said.viewId, tester.view.viewId);
    expect(said.textDirection, TextDirection.ltr);
  });
}
