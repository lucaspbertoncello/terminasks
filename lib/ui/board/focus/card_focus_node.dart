import 'package:flutter/widgets.dart';

/// The focus of a card, which may also arrive without the column scrolling to
/// it.
class CardFocusNode extends FocusNode {
  /// Creates a focus that no card uses yet.
  CardFocusNode({super.debugLabel});

  /// Whether the last request was [requestQuietly].
  bool get isQuiet => _isQuiet;
  bool _isQuiet = false;

  @override
  void requestFocus([FocusNode? node]) {
    _isQuiet = false;
    super.requestFocus(node);
  }

  /// Takes the focus and leaves the column where it is.
  void requestQuietly() {
    requestFocus();
    _isQuiet = true;
  }
}
