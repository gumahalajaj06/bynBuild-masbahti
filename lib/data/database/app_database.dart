import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static Future<Database> open({String? pathOverride}) async {
    final path = pathOverride ?? p.join(await getDatabasesPath(), 'masbaha.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, v) async {
        await db.execute(
            'CREATE TABLE state(id INTEGER PRIMARY KEY, dhikr_id INTEGER NOT NULL, count INTEGER NOT NULL, goal INTEGER NOT NULL, rounds INTEGER NOT NULL)');
        await db.execute(
            'CREATE TABLE daily(day TEXT NOT NULL, dhikr_id INTEGER NOT NULL, count INTEGER NOT NULL, PRIMARY KEY(day, dhikr_id))');
        await db.execute(
            'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)');
      },
    );
  }
}
