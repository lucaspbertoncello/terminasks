import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/filters/filter_list.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';

/// Closes the list of a filter, if one is open, without selecting a card.
void closeFilterList(Ref ref) {
  // Taken off the screen with the focus, a line of the list would hand it back
  // to a card, which would be selected.
  final focused = FocusManager.instance.primaryFocus;
  if (focused?.context?.findAncestorWidgetOfExactType<FilterList>() != null) {
    focused?.unfocus();
  }
  ref.read(openFacetProvider.notifier).close();
}
