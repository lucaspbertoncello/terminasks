import 'dart:ui';

/// Which link a menu is about, by its number in the text of the note, from 0,
/// with its address; and where the menu opens, in the window.
typedef LinkPlace = ({int link, String address, Offset at});
