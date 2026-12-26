import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/links/link_actions_provider.dart';
import 'package:terminasks/ui/notes/links/link_menu_area.dart';
import 'package:terminasks/ui/notes/links/link_place.dart';
import 'package:terminasks/ui/notes/text/note_field.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';

/// What the text of an open note does with its links.
final class NoteTextLinks {
  /// Creates it over the providers that [_ref] reaches.
  NoteTextLinks(this._ref);

  final WidgetRef _ref;

  /// Reaches the menu of the links.
  final GlobalKey<LinkMenuAreaState> menuKey = GlobalKey();

  /// Reaches the field where the note is written.
  final GlobalKey<NoteFieldState> fieldKey = GlobalKey();

  /// Opens the link number [link] of [text], from 0, out of the app.
  void open(NoteTextController text, int link) {
    final found = text.links.elementAtOrNull(link);
    if (found != null) {
      unawaited(_ref.read(linkActionsProvider).open(found.address));
    }
  }

  /// Opens the menu of the link at [place]. A field that has the focus gets it
  /// back.
  void openMenu(LinkPlace place) {
    fieldKey.currentState?.lendFocus();
    menuKey.currentState?.open(place);
  }

  /// Hears that the menu closed and the focus went somewhere else.
  void leaveMenu() => fieldKey.currentState?.endLoan();

  /// Tells that a link of the field got another address.
  void tellChanged() => _ref.read(linkActionsProvider).tellChanged();

  /// Selects the address of the link number [link], from 0, in the field.
  void edit(int link) => fieldKey.currentState?.editLink(link);
}
