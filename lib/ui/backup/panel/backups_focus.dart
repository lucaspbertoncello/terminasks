import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/backup/panel/backup_row_focus.dart';
import 'package:terminasks/ui/board/layer/line_focuses.dart';
import 'package:terminasks/ui/board/layer/panel_focus.dart';

/// The focus of each line of the panel of the copies, by the file name of its
/// copy, and of its box.
final class BackupsFocus extends LineFocuses<BackupRowFocus> {
  /// Creates the focus of a panel.
  BackupsFocus() : super(BackupRowFocus.new);

  /// The focus of the box, where it is when the panel opens with a key.
  final FocusNode box = FocusNode();

  // Whether a copy was asked to take the place of the data, and nothing was
  // wrong since then.
  bool _isWaiting = false;

  /// Keeps the focus on the box while a copy comes.
  void waitForRestore() {
    _isWaiting = true;
    box.requestFocus();
  }

  /// Takes the focus that waits on the box to `restaurar` of the copy that
  /// [failed] to be restored, if one did and it is one of [lines].
  void followRestore({required String? failed, required List<String> lines}) {
    if (!_isWaiting || failed == null) {
      return;
    }
    _isWaiting = false;
    if (!lines.contains(failed)) {
      return;
    }
    // `restaurar` takes no focus until it answers again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (box.context?.mounted ?? false) {
        passFocusOfLine(
          isInLine: box.hasPrimaryFocus,
          isAsked: true,
          findHeir: () => of(failed).restore,
        );
      }
    });
  }

  /// Lets go of the lines of [before] that are not [left], and gives the
  /// question that stays of the one that was [asked]. The focus of a line that
  /// leaves goes to `restaurar` of the next one, or of the one before when it
  /// was the last, or to the box without any.
  String? followLines({
    required List<String> before,
    required List<String> left,
    required String? asked,
  }) {
    var question = asked;
    for (final id in before) {
      if (left.contains(id)) {
        continue;
      }
      passFocusOfLine(
        isInLine: isIn(id),
        isAsked: question == id,
        findHeir: () {
          final heir = heirLine(id, before: before, left: left);
          return heir == null ? box : of(heir).restore;
        },
      );
      if (question == id) {
        question = null;
      }
      forget(id);
    }
    return question;
  }

  @override
  void dispose() {
    super.dispose();
    box.dispose();
  }
}
