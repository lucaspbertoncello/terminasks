import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/shell/finish_writes.dart';

/// Holds the end of the app until what was asked to be saved is saved, and what
/// was written in the notes too, 2 s at most.
class CloseGuard extends StatefulWidget {
  /// Creates the guard around [child], which it does not change.
  const CloseGuard({required this.child, super.key});

  /// What is on the screen while the app is open.
  final Widget child;

  @override
  State<CloseGuard> createState() => _CloseGuardState();
}

class _CloseGuardState extends State<CloseGuard> {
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
    await finishWrites(ProviderScope.containerOf(context, listen: false));
    return AppExitResponse.exit;
  }
}
