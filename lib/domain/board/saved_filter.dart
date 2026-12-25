import 'dart:convert';

import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/filter_options.dart';

/// The text in which the choices of [filter] are saved. The words to look for
/// are not saved.
String saveFilter(BoardFilter filter) {
  return jsonEncode({
    for (final facet in FilterFacet.values)
      facet.code: filter.chosen(facet).toList(),
  });
}

/// The filter saved in [saved]. What cannot be read, or is no option of its
/// facet, is forgotten.
///
/// Any category is taken: `onlyWith` forgets the ones that are gone.
BoardFilter filterFromSaved(String? saved) {
  final fields = _fieldsOf(saved);
  var filter = BoardFilter.empty;
  for (final facet in FilterFacet.values) {
    for (final code in _codesOf(facet, fields[facet.code])) {
      filter = filter.toggled(facet, code);
    }
  }
  return filter;
}

Map<String, Object?> _fieldsOf(String? saved) {
  if (saved == null) {
    return const {};
  }
  try {
    final Object? decoded = jsonDecode(saved);
    return decoded is Map<String, Object?> ? decoded : const {};
  } on FormatException {
    return const {};
  }
}

Set<String> _codesOf(FilterFacet facet, Object? list) {
  if (list is! List<Object?>) {
    return const {};
  }
  final known = {
    for (final option in filterOptions(facet, const [])) option.code,
  };
  return {
    for (final code in list)
      if (code is String &&
          (facet == FilterFacet.category || known.contains(code)))
        code,
  };
}
