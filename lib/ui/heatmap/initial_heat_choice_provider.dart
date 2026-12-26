import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';

/// The choice the heatmap opens with. The startup overrides it with the saved
/// one.
final Provider<HeatChoice> initialHeatChoiceProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives the choice.'),
);
