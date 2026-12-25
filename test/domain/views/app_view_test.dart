import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';

void main() {
  test('each view has the code that is saved and the label on its button', () {
    expect(AppView.values.map((view) => (view.code, view.label)), [
      ('status', 'quadro'),
      ('agenda', 'agenda'),
    ]);
  });
}
