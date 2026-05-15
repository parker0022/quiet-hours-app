import 'package:drift/drift.dart';

class Sessions extends Table {

  TextColumn get id => text() ();

  IntColumn get startedAt => integer() ();

  IntColumn get endedAt => integer() ();

  IntColumn get durationMin => integer() ();

  TextColumn get status => text() ();

  TextColumn get mood => text().nullable() ();

  IntColumn get createdAt => integer() ();

  @override
  Set<Column> get primaryKey => {id};
  
}