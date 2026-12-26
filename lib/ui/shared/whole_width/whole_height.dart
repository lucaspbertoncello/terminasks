import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_side.dart';

/// As high as its child in whole physical pixels: 18 px of text would end in
/// the middle of one on a screen at 125%.
class WholeHeight extends WholeSide {
  /// Creates a box around [child].
  const WholeHeight({required super.child, super.key})
    : super(axis: Axis.vertical);
}
