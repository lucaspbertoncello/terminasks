import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/shared/plain_text/plain_text.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// What the board shows of a day: the options chosen in each facet and the
/// words to look for.
///
/// Inside a facet any chosen option serves; between facets all must hold.
final class BoardFilter {
  const BoardFilter._(this._chosen, this.text);

  /// The filter that keeps every task.
  static const BoardFilter empty = BoardFilter._({}, '');

  final Map<FilterFacet, Set<String>> _chosen;

  /// The words to look for, as they were typed.
  final String text;

  /// The codes chosen in [facet], which cannot be changed.
  Set<String> chosen(FilterFacet facet) => _chosen[facet] ?? const {};

  /// Whether it may leave some task out.
  bool get isActive =>
      FilterFacet.values.any((facet) => chosen(facet).isNotEmpty) ||
      plainText(text).isNotEmpty;

  /// Whether the column of [status] may be there: no status is chosen, or this
  /// one is.
  bool showsColumn(TaskStatus status) {
    final statuses = chosen(FilterFacet.status);
    return statuses.isEmpty || statuses.contains(status.code);
  }

  /// Whether [task] is shown, with [categoryIds] as the categories there are.
  bool matches(Task task, {required Set<String> categoryIds}) {
    final isChosen = FilterFacet.values.every(
      (facet) => matchesFacet(facet, task, categoryIds: categoryIds),
    );
    final words = plainText(text);
    return isChosen &&
        (words.isEmpty ||
            plainText('${task.title} ${task.description}').contains(words));
  }

  /// Whether [task] passes what is chosen in [facet] alone.
  bool matchesFacet(
    FilterFacet facet,
    Task task, {
    required Set<String> categoryIds,
  }) {
    final codes = chosen(facet);
    return codes.isEmpty ||
        codes.contains(facetCode(facet, task, categoryIds: categoryIds));
  }

  /// This filter with the option [code] of [facet] chosen, or no longer chosen
  /// when it was.
  BoardFilter toggled(FilterFacet facet, String code) {
    final codes = {...chosen(facet)};
    if (!codes.remove(code)) {
      codes.add(code);
    }
    return _withChosen(facet, codes);
  }

  /// This filter with nothing chosen in [facet].
  BoardFilter cleared(FilterFacet facet) => _withChosen(facet, const {});

  /// This filter looking for [text].
  BoardFilter withText(String text) => BoardFilter._(_chosen, text);

  /// This filter without the categories that are not among [categoryIds]. The
  /// option of no category stays.
  BoardFilter onlyWith(Set<String> categoryIds) {
    return _withChosen(FilterFacet.category, {
      for (final code in chosen(FilterFacet.category))
        if (code == noCategoryCode || categoryIds.contains(code)) code,
    });
  }

  BoardFilter _withChosen(FilterFacet facet, Set<String> codes) {
    return BoardFilter._({..._chosen, facet: Set.unmodifiable(codes)}, text);
  }

  @override
  bool operator ==(Object other) =>
      other is BoardFilter &&
      other.text == text &&
      FilterFacet.values.every(
        (facet) =>
            other.chosen(facet).length == chosen(facet).length &&
            other.chosen(facet).containsAll(chosen(facet)),
      );

  @override
  int get hashCode => Object.hash(
    text,
    Object.hashAll([
      for (final facet in FilterFacet.values)
        Object.hashAllUnordered(chosen(facet)),
    ]),
  );

  @override
  String toString() => 'BoardFilter($_chosen, text: $text)';
}
