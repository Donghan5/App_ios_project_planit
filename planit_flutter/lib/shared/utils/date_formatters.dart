import 'package:intl/intl.dart';

import '../constants/strings.dart';

/// Section header: e.g. "2026년 2월 22일 일요일" (Korean long date)
final sectionFormatter = DateFormat.yMMMMEEEEd('ko_KR');

/// List tile time: e.g. "오후 3:30" (Korean short time)
final timeFormatter = DateFormat.jm('ko_KR');

/// Detail view: e.g. "26. 2. 22. 오후 3:30:00" (short date + medium time)
final detailFormatter = DateFormat('yy. M. d. a h:mm:ss', 'ko_KR');

/// e.g. 90 → "1시간 30분"
String formatDuration(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return [
    if (hours > 0) '$hours${Strings.durationHour}',
    if (rest > 0 || hours == 0) '$rest${Strings.durationMinute}',
  ].join(' ');
}
