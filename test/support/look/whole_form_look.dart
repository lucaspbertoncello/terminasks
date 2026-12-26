import 'dart:ui';

// Today's app has a line for the note between the description and the day,
// which this form does not have yet. Its box is that much higher, and so what
// is above the line starts half of it higher, and what is below, half lower.
const double _halfNoteLine = 17.5;

const Set<String> _aboveTheNote = {
  'form/title',
  'form/close',
  'form/label:0',
  'form/label:1',
  'form/titleField',
  'form/descriptionField',
};

/// Whether this app draws [path], a part of the form of a whole routine in the
/// [state] of `command_look.json`, as today's app does.
///
/// Not the box, which is higher there, nor the line of the note. While it asks
/// whether to stop, `cancelar` and `salvar em todos` leave the foot, and
/// `deleteConfirm` is `deleteStop` measured twice.
bool isWholeFormPartOfToday(String state, String path) {
  if (path == 'form' || path.startsWith('form/note')) {
    return false;
  }
  return state != 'routineFormStop' ||
      !const {
        'form/cancel',
        'form/submit',
        'form/deleteConfirm',
      }.contains(path);
}

/// How far from today's place this app draws [path].
Offset wholeFormShift(String path) {
  if (!path.startsWith('form/')) {
    return Offset.zero;
  }
  return Offset(
    0,
    _aboveTheNote.contains(path) ? _halfNoteLine : -_halfNoteLine,
  );
}
