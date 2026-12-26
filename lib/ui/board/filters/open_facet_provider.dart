import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// The facet whose list is open. One opened by the keyboard takes the focus.
typedef OpenFacet = ({FilterFacet facet, bool isByKeyboard});

/// The list of options that is open in the filters, or null when none is.
final NotifierProvider<OpenFacetNotifier, OpenFacet?> openFacetProvider =
    NotifierProvider(OpenFacetNotifier.new);

/// Opens and closes the lists of options.
class OpenFacetNotifier extends Notifier<OpenFacet?> {
  @override
  OpenFacet? build() => null;

  /// Opens the list of [facet] in place of the one that was open.
  void open(FilterFacet facet, {bool isByKeyboard = false}) {
    state = (facet: facet, isByKeyboard: isByKeyboard);
    ref.read(playSoundProvider)(AppSound.open);
  }

  /// Leaves no list open, without a sound.
  void close() => state = null;

  /// Opens the list that a filter asks for, or closes the open one when it asks
  /// for none.
  void put(OpenFacet? asked) {
    if (asked == null) {
      close();
      return;
    }
    open(asked.facet, isByKeyboard: asked.isByKeyboard);
  }
}
