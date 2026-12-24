import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';
import 'package:terminasks/ui/window/window_button.dart';
import 'package:terminasks/ui/window/window_glyph_painter.dart';

/// The buttons that minimize, maximize or restore, and close the window.
class WindowButtons extends ConsumerWidget {
  /// Creates the three buttons, side by side.
  const WindowButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final window = ref.watch(appWindowProvider);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        WindowButton(
          glyph: WindowGlyph.minimize,
          label: 'minimizar',
          onPressed: window.minimize,
        ),
        ValueListenableBuilder(
          valueListenable: window.isMaximized,
          builder: (_, isMaximized, _) => WindowButton(
            glyph: isMaximized ? WindowGlyph.restore : WindowGlyph.maximize,
            label: isMaximized ? 'restaurar' : 'maximizar',
            onPressed: window.toggleMaximized,
          ),
        ),
        WindowButton(
          glyph: WindowGlyph.close,
          label: 'fechar',
          onPressed: window.close,
        ),
      ],
    );
  }
}
