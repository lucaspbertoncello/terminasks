import 'dart:async';

import '../pump/pump_gate.dart';
import 'fake_backup_folder.dart';

/// A folder that swaps only when the test lets it, and that says how the
/// [database] was when it was asked.
final class HeldBackupFolder extends FakeBackupFolder {
  /// Creates the folder of the copies of [database].
  HeldBackupFolder({required this.data, super.copies});

  /// The database that is open when the app begins.
  final WatchedDatabase data;

  /// What a swap waits for.
  final Completer<void> gate = Completer();

  /// How many times [data] was closed at each swap that was asked, in order.
  final List<int> closesAtSwap = [];

  @override
  Future<void> swap(DateTime moment) async {
    closesAtSwap.add(data.closes);
    await gate.future;
    await super.swap(moment);
  }
}
