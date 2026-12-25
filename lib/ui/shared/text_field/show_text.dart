import 'package:flutter/widgets.dart';

/// Writes in a field what changed outside of it.
extension ShowText on TextEditingController {
  /// Puts [shown] in the field, with the cursor at its end. When it is already
  /// there, the cursor and the selection stay.
  void show(String shown) {
    if (shown == text) {
      return;
    }
    value = TextEditingValue(
      text: shown,
      selection: TextSelection.collapsed(offset: shown.length),
    );
  }

  /// As [show], but when all of the old text was selected, all of [shown] is.
  void showInPlace(String shown) {
    final isAllSelected =
        !selection.isCollapsed &&
        selection.start == 0 &&
        selection.end == text.length;
    show(shown);
    if (isAllSelected) {
      selection = TextSelection(baseOffset: 0, extentOffset: shown.length);
    }
  }
}
