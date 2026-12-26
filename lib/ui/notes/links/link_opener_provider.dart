import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/links/link_opener.dart';

/// Who opens the links of the notes. The startup gives the system.
final Provider<LinkOpener> linkOpenerProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives the system.'),
);
