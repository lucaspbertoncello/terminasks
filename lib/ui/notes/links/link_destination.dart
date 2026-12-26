import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/links/link_address.dart';
import 'package:terminasks/ui/shared/small_text/tall_small_text.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Where the link goes, cut with `…` in a room that is too narrow, over the
/// line that parts it from what can be done.
class LinkDestination extends StatelessWidget {
  /// Creates it for a link that goes to [address].
  const LinkDestination(this.address, {super.key});

  static const double _above = 6;
  static const double _side = 10;
  static const double _below = 8;

  // From the line to what can be done.
  static const double _gap = 4;

  /// The whole address, which is said when the mouse stops on it.
  final String address;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return Padding(
      padding: EdgeInsets.only(bottom: metrics.snap(_gap)),
      child: TerminalTooltip(
        text: address,
        child: Container(
          key: const ValueKey('destination'),
          padding: EdgeInsets.fromLTRB(
            metrics.snap(_side),
            metrics.snap(_above),
            metrics.snap(_side),
            metrics.snap(_below),
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: colors.line, width: metrics.hairline),
            ),
          ),
          child: TallSmallText(
            child: Text(
              shortAddress(address),
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: typography.small.copyWith(color: colors.fg3),
            ),
          ),
        ),
      ),
    );
  }
}
