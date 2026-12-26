/// What the app shows of the tasks.
enum AppView {
  /// The open day, in columns by status.
  board(code: 'status', label: 'quadro'),

  /// The open week, in hours.
  agenda(code: 'agenda', label: 'agenda'),

  /// The year of the open day, with a cell for each day.
  heatmap(code: 'heatmap', label: 'heatmap');

  const AppView({required this.code, required this.label});

  /// What is saved for this view, and what the status bar calls it.
  final String code;

  /// The name of this view on its button.
  final String label;
}

/// Reads the view that was [saved]. It is the board when nothing was saved and
/// when the code is not known.
AppView appViewFromSaved(String? saved) {
  return AppView.values.firstWhere(
    (view) => view.code == saved,
    orElse: () => AppView.board,
  );
}
