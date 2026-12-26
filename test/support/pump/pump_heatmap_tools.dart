import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/heatmap/tools/heatmap_tools.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../look/heatmap_state.dart';
import '../look/pump_look.dart';
import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

// The width of the bar in the window of 1920 px.
const double _fullToolsWidth = 1886;

/// A bar of the heatmap on the screen: what is chosen, the list that is open
/// and what the bar asked for, in order.
typedef ShownHeatmapTools = ({
  ValueNotifier<HeatChoice> choice,
  ValueNotifier<OpenFacet?> openFacet,
  List<String> asks,
});

// What a test of the bar starts with.
ShownHeatmapTools _newTools({HeatChoice choice = const HeatChoice()}) {
  final shown = (
    choice: ValueNotifier(choice),
    openFacet: ValueNotifier<OpenFacet?>(null),
    asks: <String>[],
  );
  addTearDown(shown.choice.dispose);
  addTearDown(shown.openFacet.dispose);
  return shown;
}

// The bar of [state], which answers what it asks as the app would.
Widget _testTools(
  ShownHeatmapTools shown,
  HeatmapState state, {
  required bool isNarrow,
  bool hasFailed = false,
}) {
  final (:choice, :openFacet, :asks) = shown;
  return ListenableBuilder(
    listenable: Listenable.merge([choice, openFacet]),
    builder: (_, _) => HeatmapTools(
      year: state.heatmap.year.year,
      choice: choice.value,
      categories: state.categories,
      counts: state.heatmap.counts,
      hasFailed: hasFailed,
      isNarrow: isNarrow,
      openFacet: openFacet.value,
      onOpenFacet: (open) => _open(shown, open),
      onStepYear: (step) => asks.add('year $step'),
      onMeasure: (measure) => _change(
        shown,
        'measure ${measure.code}',
        choice.value.copyWith(measure: measure),
      ),
      onUnit: (unit) => _change(
        shown,
        'unit ${unit.code}',
        choice.value.copyWith(unit: unit),
      ),
      onToggleCategory: (code) => _toggle(shown, code),
      onClearCategories: () => _clear(shown),
    ),
  );
}

void _open(ShownHeatmapTools shown, OpenFacet? open) {
  final how = (open?.isByKeyboard ?? false) ? ' by keyboard' : '';
  shown.asks.add(open == null ? 'close' : 'open$how');
  shown.openFacet.value = open;
}

void _change(ShownHeatmapTools shown, String ask, HeatChoice next) {
  shown.asks.add(ask);
  shown.choice.value = next;
}

void _toggle(ShownHeatmapTools shown, String code) {
  final choice = shown.choice.value;
  final filter = choice.filter.toggled(FilterFacet.category, code);
  _change(shown, 'toggle $code', choice.copyWith(filter: filter));
}

void _clear(ShownHeatmapTools shown) {
  final choice = shown.choice.value;
  final filter = choice.filter.cleared(FilterFacet.category);
  _change(shown, 'clear', choice.copyWith(filter: filter));
}

/// Shows the bar of the measured state `heatmap` in a room [width] wide, in the
/// corner of the screen, inside [capturedKey]. The keys that the bar does not
/// keep go up to [onKeyAbove].
Future<ShownHeatmapTools> pumpHeatmapTools(
  WidgetTester tester, {
  double width = _fullToolsWidth,
  double pixelRatio = 1,
  bool isNarrow = false,
  bool hasFailed = false,
  HeatChoice choice = const HeatChoice(),
  ValueChanged<LogicalKeyboardKey>? onKeyAbove,
}) async {
  final shown = _newTools(choice: choice);
  await pumpThemed(
    tester,
    // The same room of 1920 by 1080 in any scale.
    physicalSize: const Size(1920, 1080) * pixelRatio,
    pixelRatio: pixelRatio,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(Tone.dark).bg,
        child: Focus(
          canRequestFocus: false,
          onKeyEvent: (_, event) {
            if (event is KeyDownEvent) {
              onKeyAbove?.call(event.logicalKey);
            }
            return KeyEventResult.ignored;
          },
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: _testTools(
                shown,
                heatmapState('heatmap'),
                isNarrow: isNarrow,
                hasFailed: hasFailed,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return shown;
}

/// Shows the bar of [state] where it was measured. A state that only measured
/// what it changes takes the place of the bar of the state [placedAs].
Future<ShownHeatmapTools> pumpMeasuredTools(
  WidgetTester tester,
  HeatmapState state, {
  String placedAs = 'heatmap',
  Tone tone = Tone.dark,
}) async {
  final rest = state.look.parts.containsKey('tools')
      ? state
      : heatmapState(placedAs);
  final place =
      rest.look.parts['tools']?.rect ??
      (throw StateError('No bar was measured'));
  final shown = _newTools(choice: state.heatmap.choice);
  await pumpLook(
    tester,
    state.look,
    SizedBox(
      width: place.width,
      child: _testTools(shown, state, isNarrow: state.window.width <= 1100),
    ),
    at: place,
    tone: tone,
  );
  return shown;
}

/// The part [name] of the bar, as `tools`, `unit:week` or `categories`.
Finder toolsPart(String name) => find.byKey(ValueKey(name));
