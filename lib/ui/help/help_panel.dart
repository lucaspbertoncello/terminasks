import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/help/help_list.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';

/// The box of the help, in the middle of its room, with the keys of the app.
/// What does not fit in it scrolls.
class HelpPanel extends StatelessWidget {
  /// Creates the box.
  const HelpPanel({super.key});

  static const double _width = 740;

  @override
  Widget build(BuildContext context) {
    return const PanelBox(
      boxKey: ValueKey('help'),
      title: 'atalhos',
      width: _width,
      child: HelpList(),
    );
  }
}
