import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/hero/day_clock.dart';
import 'package:terminasks/ui/board/hero/day_date.dart';

import '../look/today_scene.dart';
import 'pump_week.dart';

/// The date as it was measured, with [day] open.
DayDate measuredDate({Day? day, VoidCallback? onPressed}) {
  return DayDate(
    day: day ?? measuredDay,
    today: measuredDay,
    clock: DayClock(now: todayScene().now),
    onPressed: onPressed ?? () {},
    isExpanded: false,
  );
}
