import 'package:drift/drift.dart';
import 'app_database.dart';
import 'sessions_table.dart';

part 'sessions_dao.g.dart';

@DriftAccessor(tables: [Sessions])

class SessionsDao extends DatabaseAccessor <AppDatabase>
    with _$SessionsDaoMixin{
      SessionsDao(super.db);

Future<void> insertSession(SessionsCompanion session) async {
  await into(sessions).insert(session);
  }

Future<void> updateMood(String id, String mood) async {
  await (update(sessions)..where((s) => s.id.equals(id)))
  .write(SessionsCompanion(mood: Value(mood)));
}

Stream<List<Session>> watchAllSessionsDesc() {
  return (select(sessions)
  ..orderBy([
    (s) => OrderingTerm(expression: s.startedAt,
  mode: OrderingMode.desc,
  ),
  ]))
  
  .watch();
}

Stream<List<Session>> watchLastNDays(int days) {
  final cutoff = DateTime.now()
  .subtract(Duration(days: days))
  .millisecondsSinceEpoch;
  return (select(sessions)
  ..where((s) => s.startedAt.isBiggerOrEqualValue(cutoff))
  ..orderBy([(s) => OrderingTerm(expression: s.startedAt,
  mode: OrderingMode.desc,
  ),
  ]))
  .watch();
}

Future<int> totalCompletedMinutes() async {
  final rows = await (select(sessions)
  ..where((s) => s.status.equals('completed')))
  .get();
  return rows.fold<int>(0, (sum, s) => sum + s.durationMin);
}

}