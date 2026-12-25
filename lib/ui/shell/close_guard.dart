import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';

/// Holds the end of the app until what was asked to be saved is saved, 2 s at
/// most.
class CloseGuard extends ConsumerStatefulWidget {
  /// Creates the guard around [child], which it does not change.
  const CloseGuard({required this.child, super.key});

  /// What is on the screen while the app is open.
  final Widget child;

  @override
  ConsumerState<CloseGuard> createState() => _CloseGuardState();
}

class _CloseGuardState extends ConsumerState<CloseGuard> {
  static const Duration _longestWait = Duration(seconds: 2);

  late final AppLifecycleListener _lifecycle;
  Future<AppExitResponse>? _answer;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onExitRequested: _askedToEnd);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  // Asked again at each click on the button that closes: the first one decides
  // for how long the app waits.
  Future<AppExitResponse> _askedToEnd() => _answer ??= _endWhenSaved();

  // An error in here goes to Flutter, which tells it and ends the app.
  Future<AppExitResponse> _endWhenSaved() async {
    final writes = ref.read(writeQueueProvider);
    await writes.settled.timeout(_longestWait, onTimeout: () {});
    return AppExitResponse.exit;
  }
}
