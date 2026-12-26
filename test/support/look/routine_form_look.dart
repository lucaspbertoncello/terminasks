import 'dart:ui';

// What the question of a fixed task hides or measures in another way.
const Set<String> _notWhileAsking = {
  'form/cancel',
  'form/onlyThisDay',
  'form/submit',
  'form/deleteConfirm',
  'form/deleteQuestion',
};

/// Whether this app draws [path], a part of the form in the [state] of
/// `routine_look.json`, as today's app does.
bool isFormPartOfToday(String state, String path) {
  return switch (state) {
    'formDelete' => !_notWhileAsking.contains(path),
    // It says something shorter here, which fits.
    'formPast' => path != 'form/submit',
    _ => true,
  };
}

/// How far from today's place this app draws [path], a part of the form in the
/// [state] of `routine_look.json`.
Offset formShiftFromToday(String state, String path) {
  return switch ((state, path)) {
    // Our main button is 62 px narrower than today's on a day that passed.
    ('formPast', 'form/cancel' || 'form/onlyThisDay') => const Offset(62, 0),
    // Where three buttons of whole width leave it.
    ('form' || 'formChanged', 'form/cancel') => const Offset(-1, 0),
    _ => Offset.zero,
  };
}

/// How many rows lower than today's this app writes [path], a part of the form
/// in the [state] of `routine_look.json`.
int formLettersDown(String state, String path) {
  return switch ((state, path)) {
    // The smallest window leaves the line of the note on half a pixel, which
    // each engine rounds its way.
    ('formPickSmallest', 'form/noteLabel' || 'form/noteHint') => 1,
    _ => 0,
  };
}
