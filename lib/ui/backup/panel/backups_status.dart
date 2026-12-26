import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/backup/panel/backups_status_values.dart';
import 'package:terminasks/ui/backup/panel/panel_columns.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The two lines at the top of the panel, the computer and S3, and why S3 said
/// no.
class BackupsStatus extends StatelessWidget {
  /// Creates the [lines].
  const BackupsStatus({
    required this.lines,
    required this.changeFocus,
    required this.onChange,
    super.key,
  });

  static const double _lineGap = 6;
  static const double _underS3 = 2;

  /// What is written.
  final StatusLines lines;

  /// The focus of `trocar a chave`.
  final FocusNode changeFocus;

  /// Hears `trocar a chave`, which only shows with it.
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final indent =
        metrics.snap(panelNameColumn * metrics.bodyCharacter) +
        metrics.snap(panelColumnGap * metrics.bodyCharacter);
    final (:computer, :bucket, :reason) = lines;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Line(index: 0, name: 'computador', value: computer),
        SizedBox(height: metrics.snap(_lineGap)),
        _Line(
          index: 1,
          name: 'S3',
          value: bucket,
          end: switch (onChange) {
            null => null,
            final change => SmallButton(
              key: const ValueKey('change'),
              label: 'trocar a chave',
              focusNode: changeFocus,
              onPressed: change,
            ),
          },
        ),
        if (reason != null)
          Padding(
            padding: EdgeInsets.only(left: indent, top: metrics.snap(_underS3)),
            child: Semantics(
              container: true,
              child: Text(
                reason,
                key: const ValueKey('reason'),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: typography.small.copyWith(color: colors.red),
              ),
            ),
          ),
      ],
    );
  }
}

/// The name of a line and what it says, cut when it does not fit.
class _Line extends StatelessWidget {
  const _Line({
    required this.index,
    required this.name,
    required this.value,
    this.end,
  });

  final int index;
  final String name;
  final StatusValue value;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final gap = SizedBox(
      width: metrics.snap(panelColumnGap * metrics.bodyCharacter),
    );
    final ink = switch (value.tone) {
      StatusTone.told => colors.fg,
      StatusTone.missing => colors.fg3,
      StatusTone.failed => colors.red,
    };
    return Semantics(
      container: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: metrics.snap(panelNameColumn * metrics.bodyCharacter),
            child: Text(
              name,
              key: ValueKey('stateName:$index'),
              style: typography.body.copyWith(color: colors.fg2),
            ),
          ),
          gap,
          Expanded(
            child: Text.rich(
              TextSpan(
                text: value.text,
                children: [
                  if (value.bucket case final bucket?)
                    TextSpan(
                      text: ' · $bucket',
                      style: TextStyle(color: colors.fg3),
                    ),
                ],
              ),
              key: ValueKey('state:$index'),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: typography.body.copyWith(color: ink),
            ),
          ),
          if (end case final end?) ...[gap, end],
        ],
      ),
    );
  }
}
