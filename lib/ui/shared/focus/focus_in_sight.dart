import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/scroll_to_show.dart';

// The rest of the box of a field around its text, with the ring.
const EdgeInsets _roomAround = EdgeInsets.all(8);

/// Gives the focus to [node], on the screen now or in the next frame, and
/// brings it into sight.
void giveFocusInSight(FocusNode node) {
  node.requestFocus();
  keepInSight(node);
}

/// Scrolls what [node] is in until it is seen whole, once it has its place.
void keepInSight(FocusNode node) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (node.context case final place? when place.mounted) {
      unawaited(
        scrollToShow(place, duration: Duration.zero, margin: _roomAround),
      );
    }
  });
}
