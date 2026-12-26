import 'package:terminasks/domain/shared/plain_text/plain_text.dart';
import 'package:terminasks/domain/views/app_view.dart';

// The words that name a view only when typed whole.
const Map<String, AppView> _otherNames = {
  'quadro': AppView.board,
  'kanban': AppView.board,
  'calendario': AppView.agenda,
  'mapa': AppView.heatmap,
  'ano': AppView.heatmap,
};

/// The view that was [typed], or null when it is none: the start of the code of
/// a view, or one of its other names, whole.
AppView? viewNamed(String typed) {
  final name = plainText(typed);
  if (name.isEmpty) {
    return null;
  }
  final started = AppView.values
      .where((view) => view.code.startsWith(name))
      .firstOrNull;
  return started ?? _otherNames[name];
}
