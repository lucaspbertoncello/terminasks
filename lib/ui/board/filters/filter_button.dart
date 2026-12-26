import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/filter_options.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/filters/filter_button_face.dart';
import 'package:terminasks/ui/board/filters/filter_button_place.dart';
import 'package:terminasks/ui/board/filters/filter_list.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/filters/release_list_focus.dart';
import 'package:terminasks/ui/board/filters/shown_whole.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/shared/popover/popover_close.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';

/// The button of a facet, with the list of its options that hangs from it.
class FilterButton extends StatelessWidget {
  /// Creates the button of [facet].
  const FilterButton({
    required this.facet,
    required this.filter,
    required this.categories,
    required this.counts,
    required this.openFacet,
    required this.focusNode,
    required this.listFocusNode,
    required this.onOpenFacet,
    required this.onToggle,
    required this.onClear,
    this.place = FilterButtonPlace.board,
    super.key,
  });

  static const double _listGap = 6;
  static const double _listMinWidth = 232;

  /// What it filters by.
  final FilterFacet facet;

  /// What is chosen.
  final BoardFilter filter;

  /// The categories there are.
  final List<Category> categories;

  /// How many tasks each option would bring, by its code.
  final Map<String, int> counts;

  /// The list that is open in the line, of this facet or of another.
  final OpenFacet? openFacet;

  /// The focus of the button.
  final FocusNode focusNode;

  /// The focus of the first line of the list.
  final FocusNode listFocusNode;

  /// Asks for a list to be open, or for none.
  final ValueChanged<OpenFacet?> onOpenFacet;

  /// Asks to choose an option, or no longer.
  final ValueChanged<String> onToggle;

  /// Asks to leave nothing chosen in [facet].
  final VoidCallback onClear;

  /// Where the button is.
  final FilterButtonPlace place;

  bool get _isOpen => openFacet?.facet == facet;

  @override
  Widget build(BuildContext context) {
    final isOpen = _isOpen;
    return ShownWhole(
      isOpen: isOpen,
      child: Popover(
        isOpen: isOpen,
        onClose: _close,
        gap: _listGap,
        minWidth: _listMinWidth,
        panelKey: const ValueKey('filterList'),
        builder: (_) => FilterList(
          facet: facet,
          categories: categories,
          chosen: filter.chosen(facet),
          counts: counts,
          firstFocusNode: listFocusNode,
          takesFocus:
              place.givesFocusToList || (openFacet?.isByKeyboard ?? false),
          onToggle: onToggle,
          onClear: onClear,
        ),
        child: KeyedSubtree(
          key: place.keyOf(facet),
          child: HearKeys(
            onKey: _enterList,
            child: Pressable(
              onPressed: _press,
              semanticLabel: 'filtrar por ${facet.label}: ${_spokenChoices()}',
              isExpanded: isOpen,
              focusNode: focusNode,
              cornerRadius: place.corner,
              builder: (_, states) => FilterButtonFace(
                // Where today's app draws the button again for another choice,
                // a new one shows it at once.
                key: place.animatesChoice
                    ? null
                    : ValueKey(filter.chosen(facet).isNotEmpty),
                name: facet.label,
                value: filterSummary(facet, filter, categories),
                hasChoice: filter.chosen(facet).isNotEmpty,
                isOpen: isOpen && place.showsOpenList,
                isHovered: states.contains(WidgetState.hovered),
                place: place,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Every choice by its name: the button only counts them from three on.
  String _spokenChoices() {
    final names = chosenNames(facet, filter, categories);
    return names.isEmpty ? facet.allLabel : names.join(', ');
  }

  void _press() {
    // A click does not give the focus by itself, as it does in a browser.
    focusNode.requestFocus();
    onOpenFacet(_isOpen ? null : (facet: facet, isByKeyboard: false));
  }

  /// Arrow down goes into the list, which it opens when needed, where the key
  /// is the button's.
  KeyEventResult _enterList(KeyEvent event) {
    if (!place.entersListByArrow ||
        event is KeyUpEvent ||
        event.logicalKey != LogicalKeyboardKey.arrowDown) {
      return KeyEventResult.ignored;
    }
    if (_isOpen) {
      listFocusNode.requestFocus();
    } else {
      onOpenFacet((facet: facet, isByKeyboard: true));
    }
    return KeyEventResult.handled;
  }

  /// Only Esc gives the focus of a line of the list back to the button. After a
  /// press outside or a change of the window, the line lets it go: taken off the
  /// screen with it, Flutter would hand it back to the button. The focus that is
  /// somewhere else, as on a card, stays there.
  void _close(PopoverClose reason) {
    if (releaseListFocus() && reason == PopoverClose.escape) {
      focusNode.requestFocus();
    }
    onOpenFacet(null);
  }
}
