import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const MethodChannel _channel = MethodChannel('terminasks/menu');

/// What each item of the menu asks of the text, by the `identifier` that the
/// item has in `macos/Runner/Base.lproj/MainMenu.xib`.
///
/// The cause is the keyboard: an item does what its key does.
@visibleForTesting
const Map<String, Intent> macMenuIntents = {
  'undo': UndoTextIntent(SelectionChangedCause.keyboard),
  'redo': RedoTextIntent(SelectionChangedCause.keyboard),
  'cut': CopySelectionTextIntent.cut(SelectionChangedCause.keyboard),
  'copy': CopySelectionTextIntent.copy,
  'paste': PasteTextIntent(SelectionChangedCause.keyboard),
  'selectAll': SelectAllTextIntent(SelectionChangedCause.keyboard),
};

/// Hears the items that edit text in the menu at the top of the screen of the
/// Mac, and does each one in what has the focus.
///
/// On the other systems nobody speaks in this channel.
void listenToMacMenu() => _channel.setMethodCallHandler(_choose);

Future<void> _choose(MethodCall call) async {
  final context = primaryFocus?.context;
  final intent = macMenuIntents[call.method];
  if (context != null && intent != null) {
    Actions.maybeInvoke(context, intent);
  }
}
