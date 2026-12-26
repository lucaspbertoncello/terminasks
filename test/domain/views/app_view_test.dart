import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';

void main() {
  test('each view has the code that is saved and the label on its button', () {
    expect(AppView.values.map((view) => (view.code, view.label)), [
      ('status', 'quadro'),
      ('agenda', 'agenda'),
      ('heatmap', 'heatmap'),
    ]);
  });

  test('the view that was saved is read by its code', () {
    for (final view in AppView.values) {
      expect(appViewFromSaved(view.code), view);
    }
  });

  test('nothing saved, and what the app does not know, are the board', () {
    for (final saved in [null, '', 'quadro', 'Agenda', 'mapa', 'mes']) {
      expect(appViewFromSaved(saved), AppView.board, reason: saved);
    }
  });
}
