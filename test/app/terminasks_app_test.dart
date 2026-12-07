import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/terminasks_app.dart';

void main() {
  testWidgets('the app opens on its empty shell', (tester) async {
    await tester.pumpWidget(const TerminasksApp());

    expect(find.byKey(TerminasksApp.shellKey), findsOneWidget);
  });

  testWidgets('the app is titled terminasks', (tester) async {
    await tester.pumpWidget(const TerminasksApp());

    final app = tester.widget<WidgetsApp>(find.byType(WidgetsApp));
    expect(app.title, 'terminasks');
  });
}
