import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_side.dart';

/// As wide as its child in whole physical pixels, so that what comes after it
/// starts on one. In a room that is too short, it takes the ones that fit.
///
/// The child is measured and drawn as it is: no count of its letters would tell
/// how wide an emoji is.
class WholeWidth extends WholeSide {
  /// Creates a box around [child].
  const WholeWidth({required super.child, super.key})
    : super(axis: Axis.horizontal);
}
