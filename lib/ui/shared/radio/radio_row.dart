import 'package:flutter/widgets.dart';

/// Radio buttons in a row, of which one is chosen, each one with its focus.
class RadioRow<T> extends StatefulWidget {
  /// Creates the row of [values], with [value] marked.
  const RadioRow({
    required this.values,
    required this.value,
    required this.onChanged,
    required this.gaps,
    required this.optionBuilder,
    super.key,
  });

  /// What can be chosen, in the order of the row.
  final List<T> values;

  /// The one that is chosen.
  final T value;

  /// Hears the one that is chosen with the mouse or the arrows.
  final ValueChanged<T> onChanged;

  /// The room before each option, one for each of the [values].
  final List<double> gaps;

  /// Builds the option of a value, which takes [focus].
  final Widget Function(int index, T value, FocusNode focus) optionBuilder;

  @override
  State<RadioRow<T>> createState() => _RadioRowState<T>();
}

class _RadioRowState<T> extends State<RadioRow<T>> {
  late final List<FocusNode> _focus = [
    for (final _ in widget.values) FocusNode(),
  ];

  @override
  void dispose() {
    for (final focus in _focus) {
      focus.dispose();
    }
    super.dispose();
  }

  void _letGo() {
    for (final focus in _focus) {
      if (focus.hasFocus) {
        focus.unfocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // As in a browser: a click anywhere else takes the focus away.
    return TapRegion(
      onTapOutside: (_) => _letGo(),
      child: RadioGroup<T>(
        groupValue: widget.value,
        onChanged: (chosen) {
          if (chosen != null) {
            widget.onChanged(chosen);
          }
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, value) in widget.values.indexed) ...[
              SizedBox(width: widget.gaps[index]),
              widget.optionBuilder(index, value, _focus[index]),
            ],
          ],
        ),
      ),
    );
  }
}
