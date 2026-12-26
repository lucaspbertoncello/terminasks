/// Whether this app draws [path], a part of the form of a whole routine in the
/// [state] of `command_look.json`, as today's app does.
///
/// While it asks whether to stop, `cancelar` and `salvar em todos` leave the
/// foot, and `deleteConfirm` is `deleteStop` measured twice.
bool isWholeFormPartOfToday(String state, String path) {
  return state != 'routineFormStop' ||
      !const {
        'form/cancel',
        'form/submit',
        'form/deleteConfirm',
      }.contains(path);
}
