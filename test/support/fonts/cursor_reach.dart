import 'package:terminasks/domain/settings/app_font.dart';

/// How far a cursor goes above the row its letters stand on, and below it, in a
/// browser: the measures that the file of [font] says, at [size], each one
/// rounded.
({int above, int below}) cursorReach(AppFont font, {required int size}) {
  final (body, small) = switch (font) {
    AppFont.geist => ((above: 15, below: 4), (above: 13, below: 4)),
    AppFont.jetbrains => ((above: 15, below: 5), (above: 13, below: 4)),
    AppFont.plex => ((above: 15, below: 4), (above: 13, below: 4)),
    AppFont.fira => ((above: 15, below: 5), (above: 13, below: 4)),
    AppFont.source => ((above: 15, below: 4), (above: 13, below: 4)),
    AppFont.roboto => ((above: 16, below: 4), (above: 14, below: 4)),
    AppFont.space => ((above: 17, below: 5), (above: 15, below: 5)),
    AppFont.inconsolata => ((above: 13, below: 3), (above: 11, below: 2)),
    AppFont.ubuntu => ((above: 12, below: 3), (above: 11, below: 2)),
    AppFont.martian => ((above: 15, below: 3), (above: 13, below: 3)),
  };
  return size == 15 ? body : small;
}
