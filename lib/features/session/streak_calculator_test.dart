import 'package:flutter_test/flutter_test.dart';
import 'package:quiet_hours/data/db/app_database.dart';
import 'package:quiet_hours/session/logic/streak_calculator.dart';


void main() {
  Session makeSession ({
    required DateTime date,
    String status = 'complete'
  }) {

    final ms = date.millisecondsSinceEpoch;
    return Session(
      id: 'session-$ms', 
      startedAt: ms, 
      endedAt: ms, 
      durationMin: 50, 
      status: status, 
      createdAt: ms,
      );
  }


  final today = DateTime(2026, 5, 1);
  final yesterday = today.subtract(const Duration(days: 1));
  final twoDaysAgo = today.subtract(const Duration(days: 2));
  final threeDaysAgo = today.subtract(const Duration(days: 3));
  final fourDaysAgo = today.subtract(const Duration(days: 4));
  final fiveDaysAgo = today.subtract(const Duration(days: 5));

  group('computeStreak', () {

    test('no sessions returns 0 current and 0 longest', () {
      final result = computeStreak([], now: today);
      expect(result.current, 0);
      expect(result.longest, 0);
    });

    test('one session was done today returns 1 current and 1 longest', () {
      final sessions = [makeSession(date: today)];
      final result = computeStreak(sessions, now: today);
      expect(result.current, 1);
      expect(result.longest, 1);
    });

    test('sessions today and yesterday returns 2 current and 2 longest', () {
      final sessions = [
        makeSession(date: today),
        makeSession(date: yesterday),
      ];
      final result = computeStreak(sessions, now: today);
      expect(result.current, 2);
      expect(result.longest, 2);
      
    });

    test('5 days in a row then gap then today returns current 1 longest 5', () {
      final sessions = [
        makeSession(date: today),

        makeSession(date: twoDaysAgo),
        makeSession(date: threeDaysAgo),
        makeSession(date: fourDaysAgo),
        makeSession(date: fiveDaysAgo),
        makeSession(date: today.subtract(const Duration(days: 6)))
        
      ];
      final result = computeStreak(sessions, now: today);
      expect(result.current, 1);
      expect(result.longest, 5);
    });

    test('two sessions on same day count as 1 streak day', () {
      final sessions = [
        makeSession(date: today),
        makeSession(date: today),

      ];
      final result = computeStreak(sessions, now: today);
      expect(result.current, 1);
      expect(result.current, 1);

    });

    test('abandoned session does not count as streak', () {
      final sessions = [
        makeSession(date: yesterday),
      ];

      final result = computeStreak(sessions, now: today);
      expect(result.current, 1);
      expect(result.longest, 1);

    });

    test('session yesterday but not today returns current 1 grace day ', () {
      final sessions = [
        makeSession(date: yesterday),
        
      ];
      final result = computeStreak(sessions, now: today);
      expect(result.current, 1);
      expect(result.longest, 1);

    });

    test('last session 2 days ago returns current 0', () {
      final sessions = [
        makeSession(date: twoDaysAgo),
      ];

      final result = computeStreak(sessions, now: today);
      expect(result.current, 0);
      expect(result.longest, 1);

    });

  });
}