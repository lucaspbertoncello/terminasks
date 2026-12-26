import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/views/view_actions.dart';

/// What takes the person from a view to another one.
final Provider<ViewActions> viewActionsProvider = Provider(ViewActions.new);
