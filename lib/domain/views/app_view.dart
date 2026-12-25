/// What the app shows of the tasks.
enum AppView {
  /// The open day, in columns by status.
  board(code: 'status', label: 'quadro'),

  /// The open week, in hours.
  agenda(code: 'agenda', label: 'agenda');

  const AppView({required this.code, required this.label});

  /// What is saved for this view, and what the status bar calls it.
  final String code;

  /// The name of this view on its button.
  final String label;
}
