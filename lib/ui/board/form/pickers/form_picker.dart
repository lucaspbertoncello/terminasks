/// What hangs from the fields of the form. One is open at a time.
enum FormPicker {
  /// The calendar of the day.
  day,

  /// The hours of the start.
  start,

  /// The hours of the end.
  end,

  /// The categories.
  category,

  /// The notes.
  note,
}

/// Asks for a picker to be open, or for it to close.
typedef ShowFormPicker = void Function(
  FormPicker picker, {
  required bool isOpen,
});
