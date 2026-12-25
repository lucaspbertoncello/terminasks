import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

/// Answers the keys that work anywhere in the app: `c` changes the tone.
///
/// It takes the focus when it appears, so the keys work with no click before,
/// and gets it back when what is inside lets it go.
class ShellKeys extends ConsumerWidget {
  /// Creates the keys around [child].
  const ShellKeys({required this.child, super.key});

  // The letter and not the key: a capital C is another one.
  static const String _toneLetter = 'c';

  /// The whole app.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FocusScope(
      autofocus: true,
      onKeyEvent: (_, event) => _answer(event, ref),
      child: child,
    );
  }

  KeyEventResult _answer(KeyEvent event, WidgetRef ref) {
    // Holding a key sends events of another type.
    final isPress = event is KeyDownEvent;
    if (!isPress || _hasModifier() || _isWriting()) {
      return KeyEventResult.ignored;
    }
    if (event.character != _toneLetter) {
      return KeyEventResult.ignored;
    }
    ref.read(toneProvider.notifier).toggle();
    return KeyEventResult.handled;
  }

  bool _hasModifier() {
    final keyboard = HardwareKeyboard.instance;
    return keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed;
  }

  /// Whether the focus is in a text field, where every key is text.
  bool _isWriting() {
    final focused = FocusManager.instance.primaryFocus?.context;
    return focused?.findAncestorWidgetOfExactType<EditableText>() != null;
  }
}
