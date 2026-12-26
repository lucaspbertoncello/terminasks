import 'package:flutter/widgets.dart';

/// One radio button of a `RadioRow`, which behaves as in a browser and is
/// drawn by who uses it.
class RadioOption<T> extends StatelessWidget {
  /// Creates the option of [value].
  const RadioOption({
    required this.value,
    required this.label,
    required this.focusNode,
    required this.builder,
    super.key,
  });

  /// What is chosen with it.
  final T value;

  /// What the screen reader calls it.
  final String label;

  /// The focus of the radio button.
  final FocusNode focusNode;

  /// Draws it, as [states] says: chosen, focused.
  final Widget Function(Set<WidgetState> states) builder;

  @override
  Widget build(BuildContext context) {
    // A browser gives the focus to the radio button that is clicked, also to
    // the chosen one; after the press, when a field has let the focus go.
    return Listener(
      onPointerUp: (_) => focusNode.requestFocus(),
      child: MergeSemantics(
        child: Semantics(
          label: label,
          child: RawRadio<T>(
            value: value,
            mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.click),
            toggleable: false,
            focusNode: focusNode,
            autofocus: false,
            groupRegistry: RadioGroup.maybeOf<T>(context),
            enabled: true,
            builder: (_, radio) => builder(radio.states),
          ),
        ),
      ),
    );
  }
}
