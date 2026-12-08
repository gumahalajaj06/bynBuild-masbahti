import 'package:masbaha/domain/entities/stats.dart';
import 'package:masbaha/domain/entities/tasbeeh_state.dart';
import 'package:masbaha/domain/repositories/tasbeeh_repository.dart';

class FakeRepository implements TasbeehRepository {
  TasbeehState? saved;
  final Map<String, String> settings = {};
  final Map<String, Map<int, int>> daily = {};
  bool failWrites = false;

  @override
  Future<TasbeehState?> loadState() async => saved;

  @override
  Future<void> saveState(TasbeehState state) async {
    if (failWrites) throw Exception('db error');
    saved = state;
  }

  @override
  Future<void> addToDaily(int dhikrId, int delta, String day) async {
    if (failWrites) throw Exception('db error');
    final m = daily.putIfAbsent(day, () => {});
    m[dhikrId] = (m[dhikrId] ?? 0) + delta;
  }

  @override
  Future<Map<String, String>> loadSettings() async => Map.of(settings);

  @override
  Future<void> saveSetting(String key, String value) async => settings[key] = value;

  @override
  Future<List<DayTotal>> lastDays(int n) async {
    final keys = daily.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final k in keys.take(n))
        DayTotal(k, daily[k]!.values.fold<int>(0, (a, b) => a + b))
    ];
  }

  @override
  Future<List<DhikrTotal>> totalsByDhikr() async {
    final t = <int, int>{};
    for (final m in daily.values) {
      m.forEach((k, v) => t[k] = (t[k] ?? 0) + v);
    }
    final l = [for (final e in t.entries) DhikrTotal(e.key, e.value)];
    l.sort((a, b) => b.count.compareTo(a.count));
    return l;
  }

  @override
  Future<void> clearHistory() async => daily.clear();
}
