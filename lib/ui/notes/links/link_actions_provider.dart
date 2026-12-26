import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/links/link_actions.dart';

/// What the person may do with the links of the notes.
final Provider<LinkActions> linkActionsProvider = Provider(LinkActions.new);
