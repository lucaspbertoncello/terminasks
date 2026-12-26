final RegExp _footOfMark = RegExp(
  r'^(folders|notePicker)/option:\d+/box: letters stand on row none, not \d+$',
);

/// Whether [difference] only says that no row is clearly the one of a lone
/// `( )`.
///
/// Its foot fades over two rows. Its place is still compared, and
/// `choice_list_look_test.dart` looks at the row on which it stands.
bool isFootOfMark(String difference) => _footOfMark.hasMatch(difference);
