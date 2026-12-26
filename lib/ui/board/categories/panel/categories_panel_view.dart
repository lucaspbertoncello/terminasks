import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/categories/category_actions_provider.dart';
import 'package:terminasks/ui/board/categories/panel/categories_panel.dart';
import 'package:terminasks/ui/board/layer/layer_frame.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The panel of the categories over the board, with the ones in the database.
class CategoriesPanelView extends ConsumerWidget {
  /// Creates the panel.
  const CategoriesPanelView({required this.onClose, super.key});

  /// Asks to close it.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(categoryActionsProvider);
    return LayerFrame(
      arrival: TerminalTheme.of(context).motion.helpIn,
      way: LayerFrame.panelWay,
      onClose: onClose,
      onKey: (_) => KeyEventResult.ignored,
      child: CategoriesPanel(
        categories: ref.watch(categoriesProvider).value ?? const [],
        onCreate: (name) async => await actions.create(name) != null,
        onRename: actions.rename,
        onRecolor: actions.recolor,
        onAsk: (id) => _ask(ref, id),
        onDelete: actions.delete,
      ),
    );
  }

  /// Whether the category [id] is used. When nobody can tell, it is.
  Future<bool> _ask(WidgetRef ref, String id) async {
    ref.read(playSoundProvider)(AppSound.open);
    try {
      return await ref.read(categoriesRepositoryProvider).isUsed(id);
    } on WriteFailure {
      return true;
    }
  }
}
