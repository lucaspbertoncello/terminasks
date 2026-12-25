import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/text_field/select_whole_line.dart';

/// Moves the focus in the order of reading and, as a browser does, selects the
/// whole text of a field of one line that it reaches.
class SelectOnTabPolicy extends ReadingOrderTraversalPolicy {
  /// Creates the policy.
  SelectOnTabPolicy() : super(requestFocusCallback: _reach);

  static void _reach(
    FocusNode node, {
    ScrollPositionAlignmentPolicy? alignmentPolicy,
    double? alignment,
    Duration? duration,
    Curve? curve,
  }) {
    FocusTraversalPolicy.defaultTraversalRequestFocusCallback(
      node,
      alignmentPolicy: alignmentPolicy,
      alignment: alignment,
      duration: duration,
      curve: curve,
    );
    selectWholeLine(node);
  }
}
