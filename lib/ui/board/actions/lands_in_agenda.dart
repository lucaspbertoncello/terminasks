import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/view_provider.dart';

/// Whether a task that was just saved lands in the agenda, and not on the
/// board.
///
/// The agenda shows the whole week and has no filter: a task that changes its
/// day is still there, and none is left out. It is asked once the task is
/// saved: the person may have changed the view meanwhile.
bool landsInAgenda(Ref ref) => ref.read(viewProvider) == AppView.agenda;
