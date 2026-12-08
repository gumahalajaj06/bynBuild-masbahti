import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utilities/date_utils.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/stats.dart';
import '../../domain/entities/tasbeeh_state.dart';
import '../../domain/repositories/tasbeeh_repository.dart';
import '../../domain/usecases/tasbeeh_engine.dart';

/// Must be overridden in main() / tests.
final repositoryProvider = Provider<TasbeehRepository>(
    (ref) => throw UnimplementedError('repositoryProvider not overridden'));

// ---------------- Settings ----------------
class SettingsController extends StateNotifier<AppSettings> {
  final TasbeehRepository _repo;
  SettingsController(this._repo) : super(const AppSettings()) {
    _load();
  }

  Future<void> _load() async {
    try {
      state = AppSettings.fromMap(await _repo.loadSettings());
    } catch (_) {}
  }

  Future<void> _save(String k, String v) async {
    try {
      await _repo.saveSetting(k, v);
    } catch (_) {}
  }

  void setThemeMode(String v) {
    state = state.copyWith(themeMode: v);
    _save('themeMode', v);
  }

  void setHaptics(bool v) {
    state = state.copyWith(haptics: v);
    _save('haptics', v ? '1' : '0');
  }

  void setSound(bool v) {
    state = state.copyWith(sound: v);
    _save('sound', v ? '1' : '0');
  }

  void setAutoNext(bool v) {
    state = state.copyWith(autoNext: v);
    _save('autoNext', v ? '1' : '0');
  }

  void setLocale(String v) {
    state = state.copyWith(locale: v);
    _save('locale', v);
  }

  void setFont(String v) {
    state = state.copyWith(font: v);
    _save('font', v);
  }

  void setBead(int v) {
    state = state.copyWith(bead: v);
    _save('bead', v.toString());
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsController, AppSettings>(
        (ref) => SettingsController(ref.watch(repositoryProvider)));

// ---------------- Tasbeeh ----------------
class TasbeehController extends StateNotifier<TasbeehState> {
  final TasbeehRepository _repo;
  final bool Function() _autoNext;
  final Map<int, int> _pending = {};
  Timer? _timer;
  bool _touched = false;

  TasbeehController(this._repo, this._autoNext)
      : super(TasbeehEngine.initial()) {
    _restore();
  }

  Future<void> _restore() async {
    try {
      final s = await _repo.loadState();
      // Do not overwrite taps made before the DB answered.
      if (s != null && !_touched) state = s;
    } catch (_) {}
  }

  /// Returns true when the goal was reached with this tap.
  bool tap() {
    _touched = true;
    final id = state.dhikrId;
    final r = TasbeehEngine.increment(state, autoNext: _autoNext());
    state = r.state;
    _pending[id] = (_pending[id] ?? 0) + 1;
    _schedule();
    return r.goalReached;
  }

  void reset() {
    _touched = true;
    state = TasbeehEngine.reset(state);
    _schedule();
  }

  void changeDhikr(int id) {
    _touched = true;
    state = TasbeehEngine.changeDhikr(state, id);
    _schedule();
  }

  void setGoal(int goal) {
    _touched = true;
    state = TasbeehEngine.setGoal(state, goal);
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), flush);
  }

  /// Writes the current state and pending daily deltas. Never throws.
  Future<void> flush() async {
    _timer?.cancel();
    final snapshot = state;
    final deltas = Map<int, int>.from(_pending);
    _pending.clear();
    try {
      await _repo.saveState(snapshot);
      final day = dayKey(DateTime.now());
      for (final e in deltas.entries) {
        await _repo.addToDaily(e.key, e.value, day);
      }
    } catch (_) {
      // Keep the deltas so the next flush retries them.
      deltas.forEach((k, v) => _pending[k] = (_pending[k] ?? 0) + v);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final tasbeehProvider =
    StateNotifierProvider<TasbeehController, TasbeehState>((ref) {
  return TasbeehController(ref.watch(repositoryProvider),
      () => ref.read(settingsProvider).autoNext);
});

// ---------------- Stats ----------------
class StatsData {
  final List<DayTotal> days;
  final List<DhikrTotal> byDhikr;
  final int today;
  final int total;
  const StatsData(this.days, this.byDhikr, this.today, this.total);
}

final statsProvider = FutureProvider.autoDispose<StatsData>((ref) async {
  await ref.read(tasbeehProvider.notifier).flush();
  final repo = ref.read(repositoryProvider);
  final days = await repo.lastDays(7);
  final by = await repo.totalsByDhikr();
  final todayKey = dayKey(DateTime.now());
  var today = 0;
  for (final d in days) {
    if (d.day == todayKey) today = d.count;
  }
  final total = by.fold<int>(0, (a, b) => a + b.count);
  return StatsData(days, by, today, total);
});
