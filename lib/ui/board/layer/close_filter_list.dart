import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/filters/release_list_focus.dart';

/// Closes the list of a filter, if one is open, without selecting a card.
void closeFilterList(Ref ref) {
  releaseListFocus();
  ref.read(openFacetProvider.notifier).close();
}
