import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/button/bar_button_face.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';
import 'package:terminasks/ui/tone/tone_switch.dart';

/// The button at the end of the status bar that turns dark into light and back.
class ToneButton extends ConsumerWidget {
  /// Creates the button, which shows the tone the app is in.
  const ToneButton({super.key});

  /// The height of the button.
  static const double height = BarButtonFace.height;

  static const String _label = 'modo claro ou escuro';

  /// How wide the button that shows [tone] is, before it is fitted to the
  /// pixels of the screen.
  static double widthOf(TerminalMetrics metrics, Tone tone) {
    return ToneSwitch.size.width +
        _Face._gap +
        BarButtonFace.widthOf(metrics, tone.label);
  }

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

/// The face of the button, with the switch before the name of the tone.
class _Face extends StatelessWidget {
  const _Face({required this.tone, required this.isHovered});

  static const double _gap = 8;

  final Tone tone;
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final room = metrics.snap(BarButtonFace.height);
    return BarButtonFace(
      name: tone.label,
      nameKey: const ValueKey('toneName'),
      isLit: isHovered,
      before: [
        Padding(
          padding: EdgeInsets.only(
            top: metrics.snap((room - ToneSwitch.size.height) / 2),
          ),
          child: ToneSwitch(tone: tone),
        ),
        SizedBox(width: metrics.snap(_gap)),
      ],
    );
  }
}
