import 'package:terminasks/domain/settings/app_font.dart';

/// The row on which a browser has the letters of a field of 15 px, from the top
/// of its line of 24.
int fieldRow(AppFont font) => switch (font) {
  AppFont.jetbrains ||
  AppFont.fira ||
  AppFont.inconsolata ||
  AppFont.ubuntu => 17,
  AppFont.geist ||
  AppFont.plex ||
  AppFont.source ||
  AppFont.roboto ||
  AppFont.space ||
  AppFont.martian => 18,
};

/// The same for a field of 13 px on a line of 20, in every font.
const int smallFieldRow = 15;
