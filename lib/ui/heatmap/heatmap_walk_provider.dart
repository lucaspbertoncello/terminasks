import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/heatmap/heatmap_walk.dart';

/// Who takes the person from day to day of the heatmap.
final Provider<HeatmapWalk> heatmapWalkProvider = Provider(HeatmapWalk.new);
