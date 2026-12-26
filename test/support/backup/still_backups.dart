import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/backups_state.dart';

/// Copies that stay as [state] says, also when somebody looks at them.
Override stillBackups(BackupsState state) {
  return backupsProvider.overrideWith(() => _StillBackups(state));
}

final class _StillBackups extends BackupsNotifier {
  _StillBackups(this._state);

  final BackupsState _state;

  @override
  BackupsState build() => _state;

  @override
  Future<void> look() async {}
}
