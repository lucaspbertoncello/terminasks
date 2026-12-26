import 'package:flutter/foundation.dart';
import 'package:terminasks/data/version/read_latest_version_provider.dart';
import 'package:terminasks/domain/version/published_version.dart';

/// What one opening of the app keeps about the last version published, for all
/// the loads of its data: the answer to its only question, and whether it was
/// already told.
final class VersionOfOpening {
  /// Creates the memory of an opening that asks with the given function.
  VersionOfOpening(this._ask);

  final ReadLatestVersion _ask;

  // Lazy: the question is only made when somebody reads it.
  late final Future<PublishedVersion?> _answer = _ask();

  bool _wasTold = false;

  /// The answer to the question, which is asked on the first call.
  Future<PublishedVersion?> read() => _answer;

  /// What to call once the new version is told; null when it already was.
  VoidCallback? get onTold => _wasTold ? null : _keepTold;

  void _keepTold() => _wasTold = true;
}
