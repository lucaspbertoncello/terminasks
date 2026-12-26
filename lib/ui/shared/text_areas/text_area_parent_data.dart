import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:terminasks/ui/shared/text_areas/text_area.dart';

/// What the paragraph knows of what is drawn for each area of it.
class TextAreaParentData extends ContainerBoxParentData<RenderBox> {
  /// What the area is.
  TextArea? area;

  /// Who hears where the area is, from the corner of the paragraph.
  ValueNotifier<List<Rect>>? pieces;

  /// Whether [other] takes the same place in the text.
  bool isWhere(TextArea other) {
    final TextArea(:start, :end, :reach, :takesLine) = other;
    return area?.start == start &&
        area?.end == end &&
        area?.reach == reach &&
        area?.takesLine == takesLine;
  }

  /// Whether [position], from the corner of the paragraph, is on the area.
  bool isAt(Offset position) {
    return pieces?.value.any((piece) => piece.contains(position)) ?? false;
  }
}
