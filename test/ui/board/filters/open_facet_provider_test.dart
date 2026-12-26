import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/sound/recorded_sounds.dart';

void main() {
  test('one list at a time: another takes its place, and closing leaves '
      'none', () {
    final container = ProviderContainer.test();
    final facets = container.read(openFacetProvider.notifier);
    expect(container.read(openFacetProvider), isNull);

    facets.open(FilterFacet.category);
    expect(container.read(openFacetProvider), (
      facet: FilterFacet.category,
      isByKeyboard: false,
    ));

    facets.open(FilterFacet.shift, isByKeyboard: true);
    expect(container.read(openFacetProvider), (
      facet: FilterFacet.shift,
      isByKeyboard: true,
    ));

    facets.close();
    expect(container.read(openFacetProvider), isNull);
  });

  test('opening a list is heard, and closing it is not', () {
    final sounds = RecordedSounds();
    final facets = ProviderContainer.test(
      overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
    ).read(openFacetProvider.notifier);

    facets.open(FilterFacet.category);
    expect(sounds.asked, [AppSound.open]);
    facets.open(FilterFacet.shift);
    expect(sounds.asked, [AppSound.open, AppSound.open]);

    facets.close();
    expect(sounds.asked, [AppSound.open, AppSound.open]);
  });

  test('what is asked opens that list, and nothing closes the open one', () {
    final sounds = RecordedSounds();
    final container = ProviderContainer.test(
      overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
    );
    final facets = container.read(openFacetProvider.notifier);
    const asked = (facet: FilterFacet.shift, isByKeyboard: true);

    facets.put(asked);
    expect(container.read(openFacetProvider), asked);
    expect(sounds.asked, [AppSound.open]);

    facets.put(null);
    expect(container.read(openFacetProvider), isNull);
    expect(sounds.asked, [AppSound.open]);
  });
}
