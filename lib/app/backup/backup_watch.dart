import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

/// Asks for the copy of the day once the app is on the screen, and again when
/// the day turns.
class BackupWatch extends ConsumerStatefulWidget {
  /// Creates the watch around [child], which it does not change.
  const BackupWatch({required this.child, super.key});

  /// What is on the screen while the app is open.
  final Widget child;

  @override
  ConsumerState<BackupWatch> createState() => _BackupWatchState();
}

class _BackupWatchState extends ConsumerState<BackupWatch> {
  @override
  void initState() {
    super.initState();
    // The copy never holds the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _askForCopy());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(todayProvider, (_, _) => _askForCopy());
    return widget.child;
  }

  void _askForCopy() {
    if (mounted) {
      unawaited(ref.read(backupsProvider.notifier).run());
    }
  }
}
