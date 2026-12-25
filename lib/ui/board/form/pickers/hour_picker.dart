import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/ui/board/form/pickers/hour_list.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';

/// The list of hours that hangs from a field.
class HourPicker extends StatelessWidget {
  /// Creates the list that hangs from [field].
  const HourPicker({
    required this.semanticLabel,
    required this.options,
    required this.chosen,
    required this.blockStart,
    required this.isOpen,
    required this.onClose,
    required this.onChoose,
    required this.field,
    super.key,
  });

  static const double _minWidth = 150;

  // Below the field, for the list to open there.
  static const double _roomNeeded = 204;

  /// The name the screen reader says.
  final String semanticLabel;

  /// Gives the hours, in order; asked only while the list is open.
  final List<ClockTime> Function() options;

  /// The hour of the form; null when it was never set.
  final ClockTime? chosen;

  /// The start of the block, when the list says how long each hour makes it.
  final ClockTime? blockStart;

  /// Whether the list is open.
  final bool isOpen;

  /// Asks to close the list.
  final VoidCallback onClose;

  /// Hears the hour that is pressed.
  final ValueChanged<ClockTime> onChoose;

  /// Where the hour is written.
  final Widget field;

  @override
  Widget build(BuildContext context) {
    return Popover(
      isOpen: isOpen,
      onClose: (_) => onClose(),
      minWidth: _minWidth,
      mayOpenUpwards: true,
      roomNeeded: _roomNeeded,
      // The bar of the list goes along the border.
      padding: EdgeInsets.zero,
      panelKey: const ValueKey('picker'),
      builder: (_) => HourList(
        semanticLabel: semanticLabel,
        options: options(),
        chosen: chosen,
        blockStart: blockStart,
        onChoose: onChoose,
      ),
      child: field,
    );
  }
}
