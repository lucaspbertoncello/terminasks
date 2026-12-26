import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/command/command_line.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/board_layers.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/sound/initial_sound_on_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../input/press_character.dart';
import '../sound/play_nothing.dart';
import '../tasks/sample_task.dart';
import 'pump_layers.dart';
import 'pump_themed.dart';

/// The command line.
final Finder commandLine = find.byKey(const ValueKey('command'));

/// What is written in the command line, and its cursor.
final Finder commandEditable = find.descendant(
  of: commandLine,
  matching: find.byType(EditableText),
);

/// Expects a text wider than the command line to be scrolled to its cursor.
void expectCursorInSight(WidgetTester tester) {
  final field = tester.state<EditableTextState>(commandEditable).renderEditable;
  final cursor = field.getLocalRectForCaret(
    commandText(tester).selection.extent,
  );
  expect(field.offset.pixels, greaterThan(0));
  expect(cursor.left, greaterThanOrEqualTo(0));
  expect(cursor.right, lessThanOrEqualTo(field.size.width));
}

/// The box of the suggestions of the command line.
final Finder hintsBox = find.byKey(const ValueKey('hints'));

/// The text of the command line, and what is selected in it.
TextEditingController commandText(WidgetTester tester) {
  return tester.widget<EditableText>(commandEditable).controller;
}

/// The names of the suggestions on the screen, in order.
List<String> hintNames(WidgetTester tester) {
  final names = tester.widgetList<TitleText>(_ofHints('name'));
  return [for (final name in names) name.text];
}

/// What the suggestions on the screen say of each name, in order.
List<String?> hintNotes(WidgetTester tester) {
  final notes = tester.widgetList<TitleText>(_ofHints('note'));
  return [for (final note in notes) note.text];
}

Finder _ofHints(String part) {
  return find.descendant(of: hintsBox, matching: find.byKey(ValueKey(part)));
}

/// Opens the command line of the app on the screen.
Future<void> openCommandLine(WidgetTester tester) async {
  layersOf(tester).open(const CommandLineLayer());
  await settleLayer(tester);
}

/// Opens the command line by its key and writes [text] in it.
Future<void> writeCommand(WidgetTester tester, String text) async {
  await pressCharacter(tester, ':');
  await settleLayer(tester);
  await writeText(tester, text);
}

/// Types [text] in the command line, presses Enter, and waits for what it does.
Future<void> runCommand(WidgetTester tester, String text) async {
  await writeCommand(tester, text);
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await settleLayer(tester);
}

/// What the command line ran, and what the app was then: whether the line was
/// still open, and whether the selected card had the focus.
typedef RunLog = List<({String text, bool isOpen, bool isOnCard})>;

/// Shows the open command line alone, 600 px wide at the foot of the screen,
/// with its suggestions and the selected card. Gives back what it runs.
///
/// Who asks for a [font] other than Geist Mono loads it first.
Future<RunLog> pumpCommandLine(
  WidgetTester tester, {
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  double pixelRatio = 1,
}) async {
  final log = RunLog.empty(growable: true);
  await pumpThemed(
    tester,
    ProviderScope(
      overrides: [
        selectedCardProvider.overrideWithValue(sampleTask()),
        soundPlayerProvider.overrideWithValue(playNothing),
        initialSoundOnProvider.overrideWithValue(true),
      ],
      child: _LineScene(log),
    ),
    tone: tone,
    font: font,
    pixelRatio: pixelRatio,
  );
  layersOf(tester).open(const CommandLineLayer());
  await tester.pump();
  await tester.pump();
  return log;
}

/// Whether the focus is on the card of [pumpCommandLine].
bool isOnCard(WidgetTester tester) {
  return tester.container().read(cardFocusProvider('t1')).hasPrimaryFocus;
}

class _LineScene extends ConsumerWidget {
  const _LineScene(this.log);

  final RunLog log;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = ref.watch(cardFocusProvider('t1'));
    return Stack(
      fit: StackFit.expand,
      children: [
        // The ground: Flutter only hears a click on something painted.
        const ColoredBox(color: Color(0xFF000000)),
        Align(
          alignment: Alignment.topLeft,
          child: Focus(
            focusNode: card,
            child: const SizedBox(width: 10, height: 10),
          ),
        ),
        const BoardLayers(),
        if (ref.watch(openLayerProvider) is CommandLineLayer)
          Align(
            alignment: Alignment.bottomLeft,
            child: SizedBox(
              width: 600,
              child: CommandLine(
                onRun: (text) => log.add((
                  text: text,
                  isOpen: ref.read(openLayerProvider) != null,
                  isOnCard: card.hasPrimaryFocus,
                )),
              ),
            ),
          ),
      ],
    );
  }
}
