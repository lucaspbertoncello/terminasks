import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/window/window_button.dart';

/// The button of the window named [label], also under a ground, which hides it
/// from the screen reader.
Finder windowButton(String label) {
  return find.byWidgetPredicate(
    (widget) => widget is WindowButton && widget.label == label,
  );
}
