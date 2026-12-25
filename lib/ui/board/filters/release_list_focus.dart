import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/filters/filter_list.dart';

/// Lets the focus go when it is on a line of a list of filters, before the list
/// leaves the screen: taken off with it, Flutter would hand the focus back to
/// the button.
void releaseListFocus() {
  final focused = FocusManager.instance.primaryFocus;
  if (focused?.context?.findAncestorWidgetOfExactType<FilterList>() != null) {
    focused?.unfocus();
  }
}
