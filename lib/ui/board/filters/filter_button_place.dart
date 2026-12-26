import 'package:flutter/foundation.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/ui/board/filters/filter_box.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';

/// Where a button of a facet is, which decides its size, its key and what it
/// does with its list.
enum FilterButtonPlace {
  /// In the line of the filters of the board.
  board(
    height: FilterBox.height,
    corner: TerminalCorners.panel,
    left: 12,
    right: 10,
    showsOpenList: true,
    entersListByArrow: true,
    givesFocusToList: false,
    animatesChoice: true,
  ),

  /// In the tools of the heatmap, where it is smaller. As in today's app, an
  /// open list neither lights it nor turns its arrow.
  heatmap(
    height: 28,
    corner: TerminalCorners.control,
    left: 10,
    right: 8,
    keyName: 'categories',
    showsOpenList: false,
    entersListByArrow: false,
    givesFocusToList: true,
    animatesChoice: false,
  );

  const FilterButtonPlace({
    required this.height,
    required this.corner,
    required this.left,
    required this.right,
    required this.showsOpenList,
    required this.entersListByArrow,
    required this.givesFocusToList,
    required this.animatesChoice,
    this.keyName,
  });

  /// How high the button is.
  final double height;

  /// The radius of its corners.
  final double corner;

  /// What stays at its left side, inside the border.
  final double left;

  /// What stays at its right side, inside the border.
  final double right;

  /// The name of its key, when it is not the one of its facet.
  final String? keyName;

  /// Whether it stays lit, with its arrow turned, while its list is open.
  final bool showsOpenList;

  /// Whether arrow down on it goes into the list.
  final bool entersListByArrow;

  /// Whether the list takes the focus however it was opened, and not only when
  /// the keyboard asked for that.
  final bool givesFocusToList;

  /// Whether the light of a choice comes and goes little by little.
  final bool animatesChoice;

  /// The key of the button of [facet] here.
  Key keyOf(FilterFacet facet) => ValueKey(keyName ?? 'filter:${facet.code}');
}
