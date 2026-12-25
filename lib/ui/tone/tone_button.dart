import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';
import 'package:terminasks/ui/tone/tone_switch.dart';

/// The button at the end of the status bar that turns dark into light and back.
class ToneButton extends ConsumerWidget {
  /// Creates the button, which shows the tone the app is in.
  const ToneButton({super.key});

  /// The height of the button.
  static const double height = 24;

  static const String _label = 'modo claro ou escuro';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tone = ref.watch(toneProvider);
    return TerminalTooltip(
      text: '$_label (c)',
      child: Pressable(
        key: const ValueKey('toneButton'),
        onPressed: () => ref.read(toneProvider.notifier).toggle(),
        semanticLabel: _label,
        isToggled: tone == Tone.light,
        cornerRadius: TerminalCorners.block,
        builder: (_, states) =>
            _Face(tone: tone, isHovered: states.contains(WidgetState.hovered)),
      ),
    );
  }
}

/// The ground of the button, with the switch and the name of the tone.
class _Face extends StatelessWidget {
  const _Face({required this.tone, required this.isHovered});

  static const double _gap = 8;

  // At each side, in characters.
  static const double _padding = 0.8;

  final Tone tone;
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final colors = theme.colors;
    final metrics = theme.metrics;
    final motion = theme.motion;
    final character = metrics.smallCharacter;
    final height = metrics.snap(ToneButton.height);
    return AnimatedContainer(
      duration: motion.hover,
      curve: motion.soft,
      height: height,
      padding: EdgeInsets.symmetric(
        horizontal: metrics.snap(_padding * character),
      ),
      decoration: BoxDecoration(
        color: isHovered ? colors.bg3 : null,
        borderRadius: BorderRadius.circular(TerminalCorners.block),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: metrics.snap((height - ToneSwitch.size.height) / 2),
            ),
            child: ToneSwitch(tone: tone),
          ),
          SizedBox(width: metrics.snap(_gap)),
          Padding(
            padding: EdgeInsets.only(
              top: metrics.snap((height - TerminalTypography.smallLine) / 2),
            ),
            // It is what puts the switch and the button on whole pixels.
            child: WholeWidth(
              key: const ValueKey('toneName'),
              child: AnimatedDefaultTextStyle(
                duration: motion.hover,
                curve: motion.soft,
                style: theme.typography.small.copyWith(
                  color: isHovered ? colors.fg : colors.fg2,
                ),
                child: Text(
                  tone.label,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
