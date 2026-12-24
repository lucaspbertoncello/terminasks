import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/tone.dart';

/// The tone the app opens in. The startup overrides it with the saved one.
final Provider<Tone> initialToneProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives the tone.'),
);
