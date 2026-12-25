/// How the saving of the open note goes, and what the head of the panel says of
/// it.
enum NoteSaveStatus {
  /// Nothing to say: the list is shown, or nothing was written.
  none(''),

  /// Something was written and is not saved yet.
  editing('editando…'),

  /// What was written is saved.
  saved('salvo'),

  /// The database refused it.
  failed('não salvou; tento de novo na próxima mudança');

  const NoteSaveStatus(this.text);

  /// What is written at the head, empty when there is nothing to say.
  final String text;
}
