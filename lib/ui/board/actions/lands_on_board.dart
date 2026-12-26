import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/view_provider.dart';

/// Whether a task that is saved now lands on the board, and not in the agenda
/// or in the heatmap.
///
/// Only the board shows a single day, through its filter. The other views do not
/// use that filter, and there no notice tells that a task left the screen, even
/// when it did: only a new one on another day is told. It is asked right before
/// the save or after it, and not when the person acted: the view may have
/// changed meanwhile.
bool landsOnBoard(Ref ref) => ref.read(viewProvider) == AppView.board;
