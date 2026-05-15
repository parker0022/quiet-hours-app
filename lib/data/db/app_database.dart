import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:quiet_hours/data/db/sessions_dao.dart';
import 'package:quiet_hours/data/db/sessions_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Sessions], daos: [SessionsDao])

class AppDatabase extends _$AppDatabase {
    AppDatabase() : super(_openConnection());

    @override
    int get schemaVersion => 1;

    SessionsDao get sessionsDao => SessionsDao(this);
  
}

LazyDatabase _openConnection() {
    return LazyDatabase(() async {
        final dbFolder = await getApplicationDocumentsDirectory();
        final file = File(p.join(dbFolder.path, 'quiet_hours.db'));
        return NativeDatabase.createInBackground(file);
    });
}