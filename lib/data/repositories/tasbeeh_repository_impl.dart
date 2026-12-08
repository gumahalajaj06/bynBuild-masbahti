import 'package:sqflite/sqflite.dart';
import '../../domain/entities/stats.dart';
import '../../domain/entities/tasbeeh_state.dart';
import '../../domain/repositories/tasbeeh_repository.dart';

/// SQLite implementation. Deliberately avoids UPSERT (needs SQLite >= 3.24)
/// so it also works on old Android versions that ship an older SQLite.
class TasbeehRepositoryImpl implements TasbeehRepository {
  final Database db;
  TasbeehRepositoryImpl(this.db);

  @override
  Future<TasbeehState?> loadState() async {
    final rows = await db.query('state', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    final r = rows.first;
    return TasbeehState(
      dhikrId: r['dhikr_id'] as int,
      count: r['count'] as int,
      goal: r['goal'] as int,
      rounds: r['rounds'] as int,
    );
  }

  @override
  Future<void> saveState(TasbeehState s) => db.insert(
        'state',
        {
          'id': 1,
          'dhikr_id': s.dhikrId,
          'count': s.count,
          'goal': s.goal,
          'rounds': s.rounds
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  @override
  Future<void> addToDaily(int dhikrId, int delta, String day) async {
    if (delta <= 0) return;
    await db.transaction((txn) async {
      final n = await txn.rawUpdate(
          'UPDATE daily SET count = count + ? WHERE day = ? AND dhikr_id = ?',
          [delta, day, dhikrId]);
      if (n == 0) {
        await txn.insert('daily', {'day': day, 'dhikr_id': dhikrId, 'count': delta});
      }
    });
  }

  @override
  Future<Map<String, String>> loadSettings() async {
    final rows = await db.query('settings');
    return {for (final r in rows) r['key'] as String: r['value'] as String};
  }

  @override
  Future<void> saveSetting(String key, String value) => db.insert(
        'settings',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  @override
  Future<List<DayTotal>> lastDays(int n) async {
    final rows = await db.rawQuery(
        'SELECT day, SUM(count) AS c FROM daily GROUP BY day ORDER BY day DESC LIMIT ?',
        [n]);
    return [for (final r in rows) DayTotal(r['day'] as String, (r['c'] as num).toInt())];
  }

  @override
  Future<List<DhikrTotal>> totalsByDhikr() async {
    final rows = await db.rawQuery(
        'SELECT dhikr_id, SUM(count) AS c FROM daily GROUP BY dhikr_id ORDER BY c DESC');
    return [
      for (final r in rows)
        DhikrTotal(r['dhikr_id'] as int, (r['c'] as num).toInt())
    ];
  }

  @override
  Future<void> clearHistory() => db.delete('daily');
}
