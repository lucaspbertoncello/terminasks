import 'package:flutter/widgets.dart';

/// Selects all the text of the field that has [focus], as a browser does with
/// one that Tab reaches. A field of many lines stays as it is.
void selectWholeLine(FocusNode focus) {
  final field = focus.context?.findAncestorStateOfType<EditableTextState>();
  if (field != null && field.widget.maxLines == 1) {
    field.selectAll(SelectionChangedCause.keyboard);
  }
}
