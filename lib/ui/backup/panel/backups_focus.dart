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

  @override
  FocusNode heirNode(BackupRowFocus line) => line.restore;

  @override
  FocusNode get emptyNode => box;

  // Whether a copy was asked to take the place of the data, and nothing was
  // wrong since then.
  bool _isWaiting = false;

  /// Keeps the focus on the box while a copy comes.
  void waitForRestore() {
    _isWaiting = true;
    box.requestFocus();
  }

  /// Takes the focus that waits on the box to `restaurar` of the copy that
  /// [failed] to be restored, if one did.
  void followRestore({required String? failed}) {
    if (!_isWaiting || failed == null) {
      return;
    }
    _isWaiting = false;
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

  @override
  void dispose() {
    super.dispose();
    box.dispose();
  }
}
