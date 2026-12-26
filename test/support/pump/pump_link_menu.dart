import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/links/link_menu.dart';

import '../input/press_and_go.dart';
import '../input/write_in_note.dart';
import 'pump_note_page.dart';
import 'pump_note_text.dart';
import 'pump_themed.dart';
import 'pump_writing.dart';

/// The box of the menu of a link, over the note.
final Finder linkMenu = find.byKey(const ValueKey('linkMenu'));

/// Opens the menu of the link at [place] from the corner of the room of the
/// text, with the right button of the mouse, and waits for it.
Future<void> openLinkMenu(WidgetTester tester, Offset place) async {
  await pressAndGo(
    tester,
    tester.getTopLeft(noteTextPlace) + place,
    buttons: kSecondaryButton,
  );
  await tester.pumpAndSettle();
  expect(linkMenu, findsOneWidget);
}

/// Writes in [longNote] with the caret at its start, out of sight, and the menu
/// open on the link of its last line. Gives who scrolls it.
Future<ScrollPosition> pumpWritingMenu(WidgetTester tester) async {
  final scroll = await pumpWriting(tester, longNote);
  noteFieldText(tester).selection = const TextSelection.collapsed(offset: 0);
  await tester.pumpAndSettle();
  scroll.jumpTo(scroll.maxScrollExtent);
  await tester.pump();
  await openLinkMenu(tester, letterPlace(79, 3) - Offset(0, scroll.pixels));
  expect(isInField(tester), isFalse);
  expect(noteField, findsOneWidget);
  return scroll;
}

/// The three things that the menu does, by their names in the code.
const List<String> linkMenuItems = ['open', 'copy', 'edit'];

/// The line of the menu that does [name], one of [linkMenuItems].
Finder linkMenuItem(String name) => find.byKey(ValueKey('item:$name'));

/// The name of the line of the menu that has the focus, or null when none has.
String? focusedLinkItem() {
  final focused = FocusManager.instance.primaryFocus?.context;
  String? name;
  focused?.visitAncestorElements((above) {
    if (above.widget.key case ValueKey<String>(:final value)
        when value.startsWith('item:')) {
      name = value.split(':').last;
    }
    return name == null;
  });
  return name;
}

/// Shows the menu of [address] alone, in the corner of the screen, and gives
/// what is asked of it.
Future<List<String>> pumpLinkMenu(
  WidgetTester tester, {
  String address = 'https://www.example.com/a',
}) async {
  final asked = <String>[];
  await pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: IntrinsicWidth(
        child: LinkMenu(
          address: address,
          onOpen: () => asked.add('open'),
          onCopy: () => asked.add('copy'),
          onEdit: () => asked.add('edit'),
          onClose: () => asked.add('close'),
        ),
      ),
    ),
  );
  await tester.pump();
  return asked;
}
