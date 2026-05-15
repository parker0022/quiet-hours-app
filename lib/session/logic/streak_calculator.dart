import 'package:quiet_hours/data/db/app_database.dart';

class StreakResult {
  final int current;
  final int longest;

  const StreakResult(this.current, this.longest); 
}

DateTime _startofDay(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

StreakResult computeStreak(
  List<Session> sessions, {
    required DateTime now,

  }) {

    final completed = sessions.where(
      (s) => s.status == 'complete',
    );

    final days = completed
    .map((s) => _startofDay(
      DateTime.fromMillisecondsSinceEpoch(s.endedAt),
    ))
    .toSet()
    .toList()
    ..sort((a,b) => b.compareTo(a));

    if(days.isEmpty) return const StreakResult(0, 0);

    int current = 0;
    DateTime cursor = _startofDay(now);

    if(!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    while(days.contains(cursor)) {
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    int longest = 0; 
    int run = 0;
    DateTime? prev;

    for (final day in days.reversed) {
      if (prev == null) {
        run = 1;

      } else {
        final difference = day.difference(prev).inDays;
        if(difference == 1) {
          run ++;

        } else {
          run = 1;
        }
      }

      prev = day;
      if(run > longest) longest = run;
    }

    return StreakResult(current, longest);

  }