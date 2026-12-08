import '../entities/stats.dart';
import '../entities/tasbeeh_state.dart';

abstract class TasbeehRepository {
  Future<TasbeehState?> loadState();
  Future<void> saveState(TasbeehState state);
  Future<void> addToDaily(int dhikrId, int delta, String day);
  Future<Map<String, String>> loadSettings();
  Future<void> saveSetting(String key, String value);
  Future<List<DayTotal>> lastDays(int n);
  Future<List<DhikrTotal>> totalsByDhikr();
  Future<void> clearHistory();
}
