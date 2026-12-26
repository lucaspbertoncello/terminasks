import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/command/command_line.dart';
import 'package:terminasks/ui/board/command/command_runner_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';
import 'package:terminasks/ui/shell/app_mode_provider.dart';
import 'package:terminasks/ui/shell/status_line_provider.dart';
import 'package:terminasks/ui/status_bar/notes_button.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/version/new_version_button.dart';
import 'package:terminasks/ui/version/new_version_provider.dart';
import 'package:terminasks/ui/version/open_new_version.dart';

/// The status bar of the app, which follows the mode, what there is to say, the
/// command line, the panel of the notes and a new version.
class StatusBarView extends ConsumerWidget {
  /// Creates the bar.
  const StatusBarView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLineOpen = ref.watch(
      openLayerProvider.select((layer) => layer is CommandLineLayer),
    );
    final published = ref.watch(newVersionProvider).value;
    return StatusBar(
      mode: ref.watch(appModeProvider),
      message: ref.watch(statusLineProvider),
      line: isLineOpen
          ? CommandLine(
              onRun: (text) =>
                  unawaited(ref.read(commandRunnerProvider).run(text)),
            )
          : null,
      newVersionButton: published == null
          ? null
          : NewVersionButton(
              version: published.version,
              onPressed: () => unawaited(openNewVersion(ref, published)),
            ),
      notesButton: NotesButton(
        isOpen: ref.watch(notesPanelProvider.select((panel) => panel.isOpen)),
        hasNotes: ref.watch(
          savedBookProvider.select((book) => book.value?.hasNotes ?? false),
        ),
        onPressed: () => ref.read(notesPanelProvider.notifier).toggle(),
      ),
    );
  }
}
